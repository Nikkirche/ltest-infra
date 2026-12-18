"""Summarize one local Bazel invocation, ignoring stale test directories."""
from collections import Counter
import argparse
import ast
import json
import os
from pathlib import Path
import sys


def results(events, logs):
    targets = {}
    with events.open() as stream:
        for line in stream:
            event = json.loads(line)
            for kind in ("targetConfigured", "targetCompleted", "testResult"):
                label = event["id"].get(kind, {}).get("label", "")
                if not label.startswith("//man-pages:"):
                    continue
                name = label.split(":")[1]
                if kind == "targetConfigured" and event.get("configured", {}).get("testSize"):
                    targets[name] = "INCOMPLETE"
                elif kind == "targetCompleted" and "failureDetail" in event.get("completed", {}):
                    targets[name] = "BUILD_FAILED"
                elif kind == "testResult":
                    targets[name] = event["testResult"]["status"]
    if not targets:
        sys.exit("No man-pages test targets in the event file")
    for name, status in sorted(targets.items()):
        path = logs / "man-pages" / name / "test.outputs" / "result.json"
        if status in {"BUILD_FAILED", "INCOMPLETE"} or not path.is_file():
            yield dict(target=name, verdict=status if status in {"BUILD_FAILED", "INCOMPLETE"} else "MISSING_OUTPUT")
            continue
        data = json.loads(path.read_text())
        if data["target"] != name:
            sys.exit(f"Unexpected result in {path}")
        verdicts = list(dict.fromkeys(run["verdict"] for run in data["runs"]))
        data["verdict"] = "/".join(verdicts)
        data["bazel"] = status
        yield data


def enabled_targets():
    inventory = Path(__file__).with_name("cases.bzl")
    cases = ast.literal_eval(ast.parse(inventory.read_text()).body[-1].value)
    for path, args in cases.items():
        if isinstance(args, list):
            page, file = path.split("/")
            yield page.split(".")[0] if file == "unmarked1.c" else file[:-2]


def ci_summary(rows):
    failures = [r for r in rows if r["verdict"] not in {"PASS", "STATUS_ONLY"}]
    counts = Counter(r["verdict"] for r in rows)
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a") as out:
        print("### Linux man-pages", file=out)
        print(f"{len(rows)} unchanged examples. {counts['PASS']} matched native output, "
              f"{counts['STATUS_ONLY']} passed status checks and {len(failures)} need review.\n", file=out)
        print("| Example | PCT 1729 | PCT 1730 |\n|---|---|---|", file=out)
        for row in failures:
            verdicts = [run["verdict"] for run in row.get("runs", [])]
            first, second = verdicts if len(verdicts) == 2 else [row["verdict"], "—"]
            print(f"| `{row['target']}` | {first} | {second} |", file=out)

    expected = set(enabled_targets())
    observed = {row["target"] for row in rows}
    if expected != observed:
        sys.exit(f"man-pages coverage differs: missing {sorted(expected - observed)}, "
                 f"unexpected {sorted(observed - expected)}")

    # Keep known compatibility gaps visible while gating the exit regression.
    for row in rows:
        if row["target"] == "envz_add" and row["verdict"] == "BUILD_FAILED":
            continue  # MainReplacer cannot yet instrument three-argument main.
        if [run.get("seed") for run in row.get("runs", [])] != [1729, 1730]:
            sys.exit(f"{row['target']}: missing or incorrect seed results")
        if row.get("bazel") not in {"PASSED", "FAILED"} or any(
            run["verdict"] in {"FORCED_UNWIND", "INFRA", "INCOMPLETE"} for run in row["runs"]
        ):
            sys.exit(f"{row['target']}: {row['verdict']}")
    for target in ("qsort", "pthread_create"):
        if not any(row["target"] == target and row["verdict"] == "PASS" for row in rows):
            sys.exit(f"{target} must match native output on both seeds")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("events", type=Path)
    parser.add_argument("logs", type=Path)
    parser.add_argument("--ci", action="store_true")
    args = parser.parse_args()
    rows = list(results(args.events, args.logs))
    for diagnostic, title in [(False, "Unchanged"), (True, "Return diagnostics")]:
        counts = Counter(r["verdict"] for r in rows if r["target"].startswith("return_") == diagnostic)
        if counts:
            print(title, sum(counts.values()), dict(counts), file=sys.stderr)
    print(json.dumps(rows, indent=2))
    if args.ci:
        ci_summary(rows)
