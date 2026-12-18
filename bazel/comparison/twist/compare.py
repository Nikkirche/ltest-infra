#!/usr/bin/env python3
"""Compare PCT executions of unchanged Twist fixtures."""

import argparse
import json
import os
from pathlib import Path
import re
import signal
import statistics
import subprocess
import sys
import time

sys.path.insert(0, str(Path.cwd() if "TEST_SRCDIR" in os.environ else Path(__file__).resolve().parents[2]))
from comparison.timing import measure_sample, round_columns, round_summary


UNPAIRED = {
    "std/StdThread.ImpossibleId": "compile_only",
    "std/StdBinarySemaphore.StressTest": "different_iteration_counts",
    "std/StdCountingSemaphore.StressTest": "different_iteration_counts",
}


def measure(tool, command, env, rounds, timeout, log):
    start = time.monotonic()
    with subprocess.Popen(command, env=env, stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT, start_new_session=True) as process:
        try:
            output, _ = process.communicate(timeout=timeout)
            timed_out = False
        except subprocess.TimeoutExpired:
            try:
                os.killpg(process.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            output, _ = process.communicate()
            timed_out = True
    seconds = time.monotonic() - start
    log.write_bytes(output)
    lines = output.decode(errors="replace").splitlines()
    if timed_out:
        verdict = "timeout"
    elif any(line.startswith("Twist fixture assertion: ") for line in lines):
        verdict = "assertion"
    elif tool == "twist":
        statuses = [line.removeprefix("Twist status: ") for line in lines
                    if line.startswith("Twist status: ")]
        if statuses:
            verdict = statuses[-1].lower().replace(" ", "_")
        elif process.returncode == 0 and lines.count(f"Twist simulations: {rounds}") == 1:
            verdict = "complete"
        elif process.returncode == 0:
            verdict = "incomplete"
        else:
            verdict = "failure"
    elif "LTest verified target failure: 4" in lines:
        verdict = "deadlock"
    elif "LTest verified target failure: 1" in lines:
        verdict = "assertion"
    elif process.returncode == 0 and "success!" in lines:
        verdict = "complete" if lines.count("Twist fixture passed") == rounds else "incomplete"
    else:
        verdict = "failure"
    return {"verdict": verdict, "seconds": seconds, "exit_code": process.returncode, "log": log.name}


def inventory(programs, ltest_env, exclusions):
    for twist, ltest in zip(programs[::2], programs[1::2], strict=True):
        fixture = twist.name.removeprefix("pair_")
        if fixture in {"static", "thread_local"}:
            yield fixture, "main", twist, ltest, False
            continue
        names = {}
        commands = {
            "twist": ([twist, "--list"], os.environ),
            "ltest": ([ltest, "--discover", "--", "--list"], ltest_env),
        }
        for tool, (command, env) in commands.items():
            output = subprocess.check_output(command, env=env, text=True).splitlines()
            discovered = [name for name in output if re.fullmatch(r"\w+\.\w+", name)]
            if not discovered or len(set(discovered)) != len(discovered):
                raise RuntimeError(f"Invalid {tool} inventory for {fixture}: {output}")
            names[tool] = set(discovered)
        for name in sorted(names["twist"] | names["ltest"]):
            workload = f"{fixture}/{name}"
            if workload in UNPAIRED:
                exclusions[workload] = UNPAIRED[workload]
            elif name in names["twist"] and name in names["ltest"]:
                yield fixture, name, twist, ltest, True
            else:
                exclusions[workload] = "twist_only" if name in names["twist"] else "ltest_only"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("preload", type=Path)
    parser.add_argument("programs", type=Path, nargs="+")
    parser.add_argument("--rounds", type=int, default=1000)
    parser.add_argument("--samples", type=int, default=3)
    parser.add_argument("--sample-timeout", type=int, default=10)
    parser.add_argument("--fixture", action="append", default=[])
    parser.add_argument("--case", action="append", default=[])
    parser.add_argument("--report-only", action="store_true")
    args = parser.parse_args()
    if min(args.rounds, args.samples, args.sample_timeout) < 1:
        parser.error("rounds, samples and sample timeout must be positive")

    out = Path(os.environ["TEST_UNDECLARED_OUTPUTS_DIR"])
    out.mkdir(parents=True, exist_ok=True)
    sdk = str(args.preload.absolute().parent)
    # Keep SDK guard initialization on the libstdc++ ABI. libc++abi's guard
    # acquires a mutex through the very interceptor being initialized.
    ltest_env = dict(os.environ, LD_BIND_NOW="1", LD_LIBRARY_PATH=sdk,
                     LD_PRELOAD=f"{args.preload.absolute()}:libstdc++.so.6")
    exclusions = {}
    cases = {(fixture, name): (twist, ltest, wheels)
             for fixture, name, twist, ltest, wheels in inventory(
                 [path.absolute() for path in args.programs], ltest_env, exclusions)}
    if set(args.fixture) - {fixture for fixture, _ in cases}:
        parser.error("unknown fixture")
    selected = {f"{fixture}/{name}": (fixture, name, *programs)
                for (fixture, name), programs in cases.items()
                if not args.fixture or fixture in args.fixture}
    if set(args.case) - selected.keys():
        parser.error("case names use fixture/Suite.Test or fixture/main")

    seeds = list(range(1729, 1729 + args.samples))
    results = {}
    print(f"{'case':<55} {'Twist':>23} {'LTest':>23} "
          f"{'LTest / Twist (us/round)':>36} {'Total ratio':>12}", flush=True)
    for case in args.case or selected:
        fixture, name, twist, ltest, wheels = selected[case]
        app_args = name.split(".") if wheels else []
        wmm = fixture == "futex" or name.startswith("StdAtomic")
        samples = []
        for index, seed in enumerate(seeds):
            def run(tool, rounds, suffix):
                if tool == "twist":
                    command = [twist, *app_args]
                    env = dict(os.environ, TWIST_COMPARISON_ROUNDS=str(rounds),
                               TWIST_COMPARISON_SEED=str(seed))
                else:
                    command = [ltest, "--strategy=pct", f"--wmm_enabled={str(wmm).lower()}",
                               f"--rounds={rounds}", f"--seed={seed}", "--", *app_args]
                    env = ltest_env
                log = out / f"{fixture}-{name}-{tool}-{index + 1}{suffix}.log"
                return measure(tool, command, env, rounds, args.sample_timeout, log)

            order = ("ltest", "twist") if index % 2 else ("twist", "ltest")
            samples.append(measure_sample(order, args.rounds, run))

        result = {"fixture": fixture, "expected": "complete", "wmm": wmm, "samples": samples}
        result.update(round_summary(samples, "twist"))
        columns = []
        for tool in ("twist", "ltest"):
            verdicts = "/".join(sorted({sample[tool]["verdict"] for sample in samples}))
            median = statistics.median(sample[tool]["seconds"] for sample in samples)
            result[f"{tool}_median_seconds"] = median
            columns.append(f"{verdicts} {median * 1000:.1f} ms")
        result["matches"] = all(r["verdict"] == "complete" for sample in samples for r in sample.values())
        ratio = ""
        if result["matches"]:
            result["ltest_over_twist"] = result["ltest_median_seconds"] / result["twist_median_seconds"]
            ratio = f'{result["ltest_over_twist"]:.2f}x'
        results[case] = result
        print(f"{case:<55} {columns[0]:>23} {columns[1]:>23} "
              f"{round_columns(result, 'twist'):>36} {ratio:>12}", flush=True)

    report = {
        "strategy": "pct",
        "rounds": args.rounds,
        "seeds": seeds,
        "sample_timeout_seconds": args.sample_timeout,
        "cases": results,
        "exclusions": exclusions,
    }
    (out / "comparison.json").write_text(json.dumps(report, indent=2) + "\n")
    return 0 if args.report_only or all(result["matches"] for result in results.values()) else 1


if __name__ == "__main__":
    raise SystemExit(main())
