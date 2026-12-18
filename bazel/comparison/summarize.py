#!/usr/bin/env python3
"""Render comparison test results as Markdown for the GitHub Actions summary."""

import argparse
from collections import Counter
from html import escape
import json
from pathlib import Path
from statistics import median
import xml.etree.ElementTree as ET


def table(headings, rows):
    print("| " + " | ".join(headings) + " |")
    print("| " + " | ".join("---" for _ in headings) + " |")
    for row in rows:
        cells = [escape(str(value)).replace("|", "&#124;") for value in row]
        print("| " + " | ".join(cells) + " |")
    print()


def expected_targets(path):
    """Use the Bazel selection from before execution, including the GenMC batch contents."""
    targets = {}
    for rule in ET.parse(path).findall("rule"):
        name = rule.get("name").split(":")[1]
        args = [node.get("value") for node in rule.findall("list[@name='args']/string")]
        targets[name] = {args[i + 1] for i, arg in enumerate(args) if arg == "--case"}
    if not targets:
        raise ValueError("empty Bazel test selection")
    return targets


def read_report(path):
    try:
        return json.loads(path.read_text())
    except (OSError, ValueError):
        print(f"Could not read `{path.parent.parent.name}/{path.name}`.\n")
        return None


def sample_result(case, tool, verdict_key, time_key):
    verdicts = sorted({sample[tool][verdict_key] for sample in case["samples"]})
    verdict = " / ".join(value.replace("_", " ") for value in verdicts)
    if time_key in case:
        return f"{case[time_key] * 1000:.1f} ms ({verdict})"
    return verdict


def estimate(case, tool, field, scale):
    value = case.get(f"{tool}_{field}_seconds")
    if value is None:
        return "—"
    return f"{value * scale:.2f}" if value > 0 else "noise"


def round_ratio(case, reference, verdict_key):
    ratio = case.get(f"ltest_over_{reference}_round")
    if ratio is not None:
        return f"{ratio:.2f}×"
    if "ltest_round_seconds" in case:
        return "noise"
    failures = {f"{tool} {one[verdict_key]}" for sample in case["samples"]
                for tool in ("ltest", reference)
                if (one := sample[tool].get("one_round")) and one[verdict_key] != "complete"}
    return "1 round — " + ", ".join(sorted(failures)) if failures else "—"


def test_outcomes(cases, reference, verdict_key):
    print("### Test outcomes\n")
    print("Each test counts once per tool. Mixed means the full-run verdict varied across samples.\n")
    counts = {}
    for engine in ("LTest", reference):
        counts[engine] = Counter()
        for case in cases:
            verdicts = {sample[engine.lower()][verdict_key] for sample in case["samples"]}
            verdict = next(iter(verdicts)) if len(verdicts) == 1 else "mixed"
            counts[engine][verdict] += 1
            if verdict == case.get("expected"):
                counts[engine]["matched"] += 1

    outcomes = set().union(*counts.values()) - {"complete", "mixed", "matched"}
    columns = ["complete", *sorted(outcomes), "mixed"]
    headings = ["Tool", "Tests", *(key.replace("_", " ").capitalize() for key in columns)]
    if any(case.get("expected", "complete") != "complete" for case in cases):
        headings.append("Matched expected")
        columns.append("matched")
    table(headings, ([engine, len(cases), *(result[key] for key in columns)]
                     for engine, result in counts.items()))


def test_timings(cases, reference, time_suffix):
    print("### Median timings across tests\n")
    print("Each eligible test has equal weight. The ratio is the median of individual "
          f"LTest / {reference} ratios.\n")
    tool = reference.lower()
    ratio_key = f"ltest_over_{tool}"
    rows = []
    for label, suffix, scale, required in [
        ("Round (µs)", "_round_seconds", 1e6, ratio_key + "_round"),
        ("Startup (ms)", "_startup_seconds", 1e3, ratio_key + "_round"),
        ("Total (ms)", time_suffix, 1e3, ratio_key),
    ]:
        pairs = []
        for case in cases:
            left, right = case.get("ltest" + suffix, 0), case.get(tool + suffix, 0)
            if required in case and left > 0 and right > 0:
                pairs.append((left, right))
        if not pairs:
            rows.append([label, 0, "—", "—", "—", "—", "—"])
            continue
        rows.append([label, len(pairs),
                     f"{median(left for left, _ in pairs) * scale:.2f}",
                     f"{median(right for _, right in pairs) * scale:.2f}",
                     f"{median(left / right for left, right in pairs):.2f}×",
                     sum(left < right for left, right in pairs),
                     sum(right < left for left, right in pairs)])
    table(["Metric", "Paired tests", "LTest", reference, "Median ratio",
           "LTest faster", f"{reference} faster"], rows)


def paired_results(paths, reference, targets):
    reports = []
    valid = True
    verdict_key = "status" if reference == "GenMC" else "verdict"
    for path in sorted(paths):
        report = read_report(path)
        target = path.parent.parent.name
        if report is None:
            valid = False
            continue
        try:
            cases = report["cases"]
            if not isinstance(cases, dict) or not cases or report["rounds"] < 1:
                raise ValueError("empty workloads or invalid round count")
            if targets is not None and reference == "GenMC" and cases.keys() != targets[target]:
                raise ValueError("workloads differ from the Bazel batch")
            for case in cases.values():
                samples = case["samples"]
                if not samples or (targets is not None and len(samples) != 3):
                    raise ValueError("missing samples")
                if targets is not None and reference == "GenMC" and (
                        [s["seed"] for s in samples] != [1729, 1730, 1731]):
                    raise ValueError("incorrect sample seeds")
                for sample in samples:
                    for tool in ("ltest", reference.lower()):
                        if not isinstance(sample[tool][verdict_key], str):
                            raise ValueError("invalid verdict")
                        if "one_round" in sample[tool]:
                            one = sample[tool]["one_round"]
                            if not isinstance(one[verdict_key], str) or one["seconds"] < 0:
                                raise ValueError("invalid one-round baseline")
                if reference != "GenMC" and (not isinstance(case["matches"], bool)
                                             or not isinstance(case["expected"], str)):
                    raise ValueError("invalid expected result")
        except (KeyError, TypeError, ValueError) as error:
            print(f"Invalid report for `{target}` ({escape(str(error))}).\n")
            valid = False
            continue
        reports.append((target, report))

    if not reports:
        print("No paired benchmark report was produced.\n")
        return False

    expected_verdict = reference in {"Relacy", "Twist"}
    tool = reference.lower()
    time_suffix = "_median_seconds" if expected_verdict else "_seconds"
    ratio_key = f"ltest_over_{tool}"
    cases = [case for _, report in reports for case in report["cases"].values()]
    test_outcomes(cases, reference, verdict_key)
    if expected_verdict:
        matches = sum(case["matches"] for case in cases)
        print(f"Both tools matched the expected verdict in every sample for **{matches}/{len(cases)}** tests.\n")
    test_timings(cases, reference, time_suffix)
    print("### Individual tests\n")
    print(f"Ratios and paired values show LTest / {reference}. "
          "Round cost is the median of (T(N) − T(1)) / (N − 1) across samples. "
          "Startup estimates include first-round overhead. Totals include startup. "
          "Noise indicates a nonpositive estimate.\n")

    headings = ["Workload", "LTest µs/round", f"{reference} µs/round", "Round ratio",
                "Startup ms", "LTest total", f"{reference} total", "Total ratio"]
    if expected_verdict:
        headings.append("Expected verdict")
    for target, report in reports:
        title = f"{target} · {len(report['cases'])} workloads · {report['rounds']} rounds per sample"
        expanded = " open" if len(reports) == 1 else ""
        print(f"<details{expanded}><summary>{escape(title)}</summary>\n")
        rows = []
        for name, case in report["cases"].items():
            ratio = f"{case[ratio_key]:.2f}×" if ratio_key in case else "—"
            row = [
                name,
                estimate(case, "ltest", "round", 1e6),
                estimate(case, tool, "round", 1e6),
                round_ratio(case, tool, verdict_key),
                " / ".join(estimate(case, engine, "startup", 1e3) for engine in ("ltest", tool)),
                sample_result(case, "ltest", verdict_key, "ltest" + time_suffix),
                sample_result(case, tool, verdict_key, tool + time_suffix),
                ratio,
            ]
            if expected_verdict:
                row.append(case["expected"] if case["matches"] else f"{case['expected']} (mismatch)")
            rows.append(row)
        table(headings, rows)
        if report.get("exclusions"):
            table(["Unpaired workload", "Reason"],
                  ((name, reason.replace("_", " ")) for name, reason in report["exclusions"].items()))
        print("</details>\n")
    return valid


def bazel_results(directory, heading, targets, exclude=(), per_target=False):
    valid = True
    counts = Counter()
    unexpected = []
    for path in sorted(directory.glob("*/test.xml")):
        target = path.parent.name
        if targets is not None and target not in targets:
            continue
        try:
            root = ET.parse(path).getroot()
        except (OSError, ET.ParseError):
            valid = False
            print(f"Could not read `{target}/test.xml`.\n")
            continue
        cases = list(root.iter("testcase"))
        # Twist's Catch2 reporter can omit passing cases without assertions.
        if next(root.iter("testsuite"), None) is None or (not cases and not per_target):
            valid = False
            print(f"Empty or invalid `{target}/test.xml`.\n")
            continue
        if target in exclude:
            continue
        statuses = [
            next((outcome for tag, outcome in (("error", "Error"), ("failure", "Failed"),
                                                ("skipped", "Skipped"))
                  if case.find(tag) is not None), "Passed")
            for case in cases
        ]
        if per_target:
            statuses = [next((outcome for outcome in ("Error", "Failed", "Passed", "Skipped")
                              if outcome in statuses), "Passed")]
        for status in statuses:
            counts[status] += 1
            if status in {"Error", "Failed"}:
                unexpected.append((target, status))

    print(f"### {heading}\n")
    if not counts:
        print("No test results were produced.\n")
        return False
    outcomes = ["Passed", "Failed", "Error", "Skipped"]
    table(["Total", *outcomes], [[sum(counts.values()), *(counts[status] for status in outcomes)]])
    if unexpected:
        print("<details><summary>Failed tests</summary>\n")
        table(["Bazel target", "Result"], unexpected)
        print("</details>\n")
    return valid


def lit_results(directory):
    print("### Native LLVM TSan\n")
    counts = []
    unexpected = []
    for build in ("static", "dynamic"):
        path = directory / "tsan" / "test.outputs" / f"native-{build}.json"
        if not path.is_file():
            print(f"No {build} lit report was produced.\n")
            continue
        report = read_report(path)
        if report is None:
            continue
        tests = report.get("tests") if isinstance(report, dict) else None
        if not isinstance(tests, list) or not tests or not all(
                isinstance(t, dict) and isinstance(t.get("code"), str)
                and isinstance(t.get("name"), str) for t in tests):
            print(f"Invalid {build} lit report.\n")
            continue
        counts.append((build, Counter(test["code"] for test in tests)))
        unexpected.extend((build, test["name"], test["code"]) for test in tests
                          if test["code"] in {"FAIL", "XPASS", "UNRESOLVED", "TIMEOUT"})

    if counts:
        verdicts = sorted({verdict for _, result in counts for verdict in result})
        rows = ([build, sum(result.values()), *(result[v] for v in verdicts)] for build, result in counts)
        table(["Build", "Tests", *verdicts], rows)
    if unexpected:
        print("<details><summary>Non-passing lit outcomes</summary>\n")
        table(["Build", "Test", "Verdict"], unexpected)
        print("</details>\n")
    return len(counts) == 2


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("suite", choices=["genmc", "smoke", "llvm-tsan", "relacy", "twist"])
    parser.add_argument("--testlogs", type=Path, default=Path("bazel-testlogs/comparison"))
    parser.add_argument("--targets", type=Path, help="Pre-run Bazel tests() query XML")
    args = parser.parse_args()
    try:
        targets = expected_targets(args.targets) if args.targets else None
    except (OSError, ET.ParseError, ValueError, IndexError) as error:
        raise SystemExit(f"Could not load Bazel test selection: {error}") from error
    package = {"smoke": "genmc", "llvm-tsan": "llvm_tsan"}.get(args.suite, args.suite)
    directory = args.testlogs / package
    valid = True
    if targets is not None:
        missing = sorted(name for name in targets if not (directory / name / "test.xml").is_file())
        if missing:
            print("Missing test reports for " + ", ".join(f"`{escape(name)}`" for name in missing) + ".\n")
            valid = False

    if package == "genmc":
        print("## GenMC comparison\n")
        batches = targets if targets is not None else (
            ["benchmark_baseline"] if args.suite == "smoke" else
            [path.name for path in directory.glob("benchmark*")])
        paths = [directory / name / "test.outputs/benchmark.json" for name in batches]
        valid &= paired_results(paths, "GenMC", targets)
        valid &= bazel_results(directory, "Bazel batches", targets)
    elif package in {"relacy", "twist"}:
        reference = package.capitalize()
        print(f"## {reference} comparison\n")
        paths = [directory / "comparison/test.outputs/comparison.json"]
        valid &= paired_results(paths, reference, targets)
        valid &= bazel_results(directory, f"Upstream {reference} suite", targets,
                               exclude=("comparison", "atomic_wait_comparison"),
                               per_target=package == "twist")
    else:
        print("## LLVM ThreadSanitizer comparison\n")
        valid &= bazel_results(directory, "LTest external tests", targets, exclude=("tsan",))
        valid &= lit_results(directory)
    if not valid:
        raise SystemExit("Incomplete benchmark reports")


if __name__ == "__main__":
    main()
