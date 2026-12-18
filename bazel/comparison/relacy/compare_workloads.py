#!/usr/bin/env python3
"""Compare randomized executions of the upstream Relacy workloads."""

import argparse
import json
import os
from pathlib import Path
import signal
import statistics
import subprocess
import time


def measure(tool, command, env, rounds, timeout, log):
    start = time.monotonic()
    with subprocess.Popen(command, env=env, stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT, start_new_session=True) as process:
        try:
            raw, _ = process.communicate(timeout=timeout)
            verdict = "failure"
        except subprocess.TimeoutExpired:
            try:
                os.killpg(process.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            raw, _ = process.communicate()
            verdict = "timeout"
    seconds = time.monotonic() - start
    log.write_bytes(raw)
    lines = raw.decode(errors="replace").splitlines()
    if verdict != "timeout":
        if tool == "relacy" and process.returncode in (0, 1):
            if "Relacy result: deadlock" in lines:
                verdict = "deadlock"
            elif "Relacy result: witness" in lines:
                verdict = "witness"
            elif "Relacy result: assertion" in lines:
                verdict = "assertion"
            elif "Relacy result: complete" in lines and f"iterations: {rounds}" in lines:
                verdict = "complete"
        elif tool == "ltest":
            if "LTest verified target failure: 4" in lines:
                verdict = "deadlock"
            elif "LTest verified target failure: 1" in lines:
                for kind in ("witness", "assertion"):
                    if any(f"Relacy workload {kind}" in line for line in lines):
                        verdict = kind
                        break
            elif process.returncode == 0 and "success!" in lines:
                verdict = "complete"
    return {"verdict": verdict, "seconds": seconds, "exit_code": process.returncode, "log": log.name}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("relacy", type=Path)
    parser.add_argument("ltest", type=Path)
    parser.add_argument("preload", type=Path)
    parser.add_argument("--rounds", type=int, default=1000)
    parser.add_argument("--samples", type=int, default=3)
    parser.add_argument("--sample-timeout", type=int, default=10)
    parser.add_argument("--fixture", action="append", default=[])
    parser.add_argument("--case", action="append", default=[])
    parser.add_argument("--report-only", action="store_true")
    args = parser.parse_args()
    if min(args.rounds, args.samples, args.sample_timeout) <= 0:
        parser.error("rounds, samples and sample timeout must be positive")

    relacy = str(args.relacy.absolute())
    ltest = str(args.ltest.absolute())
    inventory = [line.split() for line in subprocess.check_output([relacy, "--list"], text=True).splitlines()]
    if set(args.fixture) - {fixture for fixture, _, _ in inventory}:
        parser.error("fixture names must match the upstream source file names without extensions")
    cases = {name: (fixture, expected) for fixture, name, expected in inventory
             if not args.fixture or fixture in args.fixture}
    if not cases or set(args.case) - cases.keys():
        parser.error("case names must match the upstream fixture names")
    out = Path(os.environ["TEST_UNDECLARED_OUTPUTS_DIR"])
    out.mkdir(parents=True, exist_ok=True)
    ltest_env = dict(os.environ, LD_BIND_NOW="1", LD_PRELOAD=str(args.preload.absolute()))
    results = {}
    print(f"{'case':<48} {'Relacy':>21} {'LTest':>21} {'LTest/Relacy':>12}", flush=True)
    for name in args.case or cases:
        fixture, expected = cases[name]
        wmm = fixture in {"memory_order", "compare_swap"}
        samples = []
        for index in range(args.samples):
            commands = {
                "relacy": ([relacy, name, str(args.rounds)], os.environ),
                "ltest": ([ltest, "--strategy=random", f"--wmm_enabled={str(wmm).lower()}",
                           f"--rounds={args.rounds}", f"--seed={1729 + index}", "--",
                           name, str(args.rounds)], ltest_env),
            }
            sample = {}
            for tool in (("ltest", "relacy") if index % 2 else ("relacy", "ltest")):
                command, env = commands[tool]
                log = out / f"{name}-{tool}-{index + 1}.log"
                sample[tool] = measure(tool, command, env, args.rounds, args.sample_timeout, log)
            samples.append(sample)

        matches = all(run["verdict"] == expected for sample in samples for run in sample.values())
        result = {"fixture": fixture, "expected": expected, "wmm": wmm, "matches": matches, "samples": samples}
        columns = []
        for tool in ("relacy", "ltest"):
            verdicts = "/".join(sorted({sample[tool]["verdict"] for sample in samples}))
            median = statistics.median(sample[tool]["seconds"] for sample in samples)
            result[f"{tool}_median_seconds"] = median
            columns.append(f"{verdicts} {median * 1000:.1f} ms")
        ratio = ""
        if matches and expected == "complete":
            result["ltest_over_relacy"] = result["ltest_median_seconds"] / result["relacy_median_seconds"]
            ratio = f'{result["ltest_over_relacy"]:.2f}x'
        results[name] = result
        print(f"{name:<48} {columns[0]:>21} {columns[1]:>21} {ratio:>12}", flush=True)

    report = "atomic-wait-comparison.json" if args.fixture == ["atomic_wait_notify"] else "comparison.json"
    (out / report).write_text(json.dumps({"rounds": args.rounds, "cases": results}, indent=2) + "\n")
    return 0 if args.report_only or all(result["matches"] for result in results.values()) else 1


if __name__ == "__main__":
    raise SystemExit(main())
