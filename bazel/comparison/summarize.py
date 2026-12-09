#!/usr/bin/env python3
"""Render comparison test results as Markdown for the GitHub Actions summary."""

import argparse
from collections import Counter
from html import escape
import json
from pathlib import Path
import xml.etree.ElementTree as ET


def table(headings, rows):
    print("| " + " | ".join(headings) + " |")
    print("| " + " | ".join("---" for _ in headings) + " |")
    for row in rows:
        cells = [escape(str(value)).replace("|", "&#124;") for value in row]
        print("| " + " | ".join(cells) + " |")
    print()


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


def paired_results(paths, reference):
    reports = []
    for path in sorted(paths):
        report = read_report(path)
        if report is not None:
            reports.append((path.parent.parent.name, report))

    if not reports:
        print("No paired benchmark report was produced.\n")
        return

    expected_verdict = reference in {"Relacy", "Twist"}
    tool = reference.lower()
    verdict_key = "verdict" if expected_verdict else "status"
    time_suffix = "_median_seconds" if expected_verdict else "_seconds"
    ratio_key = f"ltest_over_{tool}"
    cases = [case for _, report in reports for case in report["cases"].values()]
    timed = sum(ratio_key in case for case in cases)
    print(f"**{len(cases)} workloads reported · {timed} with timing ratios**\n")
    print("Times are median wall-clock durations across samples.\n")
    if expected_verdict:
        matches = sum(case["matches"] for case in cases)
        print(f"**{matches}/{len(cases)}** matched the expected verdict in every sample.\n")

    headings = ["Workload", "LTest", reference, f"LTest / {reference}"]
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


def bazel_results(directory, heading, exclude=(), per_target=False):
    counts = Counter()
    unexpected = []
    for path in sorted(directory.glob("*/test.xml")):
        target = path.parent.name
        if target in exclude:
            continue
        try:
            cases = list(ET.parse(path).iter("testcase"))
        except (OSError, ET.ParseError):
            print(f"Could not read `{target}/test.xml`.\n")
            continue
        statuses = [
            next((outcome for tag, outcome in (("error", "Error"), ("failure", "Failed"),
                                                ("skipped", "Skipped"))
                  if case.find(tag) is not None), "Passed")
            for case in cases
        ]
        if per_target:
            # Catch2 may omit testcase entries for passing tests with no Catch2 assertions.
            statuses = [next((outcome for outcome in ("Error", "Failed", "Passed", "Skipped")
                              if outcome in statuses), "Passed")]
        for status in statuses:
            counts[status] += 1
            if status in {"Error", "Failed"}:
                unexpected.append((target, status))

    print(f"### {heading}\n")
    if not counts:
        print("No test results were produced.\n")
        return
    outcomes = ["Passed", "Failed", "Error", "Skipped"]
    table(outcomes, [[counts[status] for status in outcomes]])
    if unexpected:
        print("<details><summary>Failed tests</summary>\n")
        table(["Bazel target", "Result"], unexpected)
        print("</details>\n")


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
        tests = report["tests"]
        counts.append((build, Counter(test["code"] for test in tests)))
        unexpected.extend((build, test["name"], test["code"]) for test in tests
                          if test["code"] in {"FAIL", "XPASS", "UNRESOLVED", "TIMEOUT"})

    if counts:
        verdicts = sorted({verdict for _, result in counts for verdict in result})
        rows = ([build] + [result[verdict] for verdict in verdicts] for build, result in counts)
        table(["Build", *verdicts], rows)
    if unexpected:
        print("<details><summary>Non-passing lit outcomes</summary>\n")
        table(["Build", "Test", "Verdict"], unexpected)
        print("</details>\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("suite", choices=["genmc", "smoke", "llvm-tsan", "relacy", "twist"])
    parser.add_argument("--testlogs", type=Path, default=Path("bazel-testlogs/comparison"))
    args = parser.parse_args()

    if args.suite in {"genmc", "smoke"}:
        directory = args.testlogs / "genmc"
        print("## GenMC comparison\n")
        paired_results(directory.glob("benchmark*/test.outputs/benchmark.json"), "GenMC")
        bazel_results(directory, "Bazel batches")
    elif args.suite == "relacy":
        directory = args.testlogs / "relacy"
        print("## Relacy comparison\n")
        paired_results(directory.glob("comparison/test.outputs/comparison.json"), "Relacy")
        bazel_results(directory, "Upstream Relacy suite",
                      exclude=("comparison", "atomic_wait_comparison"))
    elif args.suite == "twist":
        directory = args.testlogs / "twist"
        print("## Twist comparison\n")
        paired_results(directory.glob("comparison/test.outputs/comparison.json"), "Twist")
        bazel_results(directory, "Upstream Twist executables", exclude=("comparison",),
                      per_target=True)
    else:
        directory = args.testlogs / "llvm_tsan"
        print("## LLVM ThreadSanitizer comparison\n")
        bazel_results(directory, "LTest external tests", exclude=("tsan",))
        lit_results(directory)


if __name__ == "__main__":
    main()
