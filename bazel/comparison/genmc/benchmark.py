#!/usr/bin/env python3
"""Measure bounded randomized runs of the same upstream programs."""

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


SEEDS = (1729, 1730, 1731)
LTEST_STRATEGY = "random"
GENMC_MODE = "random"


def measure(tool, command, rounds, log, environment, timeout):
    start = time.monotonic()
    with subprocess.Popen(command, cwd=os.environ["TEST_TMPDIR"], env=environment,
                          stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                          start_new_session=True) as process:
        try:
            raw, _ = process.communicate(timeout=timeout)
            status = "complete" if process.returncode == 0 else "failed"
        except subprocess.TimeoutExpired:
            try:
                os.killpg(process.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            raw, _ = process.communicate()
            status = "timeout"
    seconds = time.monotonic() - start
    log.write_bytes(raw)
    output = raw.decode(errors="replace")
    if tool == "genmc":
        count = re.search(r"^Number of complete executions explored: (\d+)", output, re.M)
        completed = int(count[1]) if count else None
        if process.returncode == 42:
            status = "target_failure"
    else:
        # LTest emits this after all requested rounds return successfully.
        completed = rounds if status == "complete" and "success!" in output.splitlines() else None
        if re.search(r"^LTest verified target failure: [134]$", output, re.M):
            status = "target_failure"
    if status == "complete" and completed != rounds:
        status = "incomplete"
    return dict(seconds=seconds, completed=completed, status=status,
                exit_code=process.returncode, log=log.name)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("genmc", type=Path)
    parser.add_argument("preload", type=Path)
    parser.add_argument("--case", nargs=3, action="append", required=True,
                        metavar=("NAME", "GENMC_IR", "LTEST_BINARY"))
    parser.add_argument("--rounds", type=int, default=1000)
    parser.add_argument("--sample-timeout", type=int, default=30)
    parser.add_argument("--report-only", action="store_true")
    parser.add_argument("--negative", action="store_true")
    args = parser.parse_args()
    if args.rounds < 1:
        parser.error("--rounds must be positive")
    if args.sample_timeout < 1:
        parser.error("--sample-timeout must be positive")

    output = Path(os.environ["TEST_UNDECLARED_OUTPUTS_DIR"])
    output.mkdir(parents=True, exist_ok=True)
    genmc = str(args.genmc.absolute())
    ltest_env = dict(os.environ, LD_BIND_NOW="1", LD_PRELOAD=str(args.preload.absolute()))
    results = {}
    success = True
    print(f"LTest {LTEST_STRATEGY.upper()} vs GenMC {GENMC_MODE}")
    print(f"{'case':<20} {'LTest (ms)':>12} {'GenMC (ms)':>12} "
          f"{'LTest / GenMC (us/round)':>36} {'Total ratio':>12}")
    for name, ir, binary in args.case:
        samples = []
        for index, seed in enumerate(SEEDS):
            def run(tool, rounds, suffix):
                if tool == "genmc":
                    command = [genmc, "-sc", "-disable-mm-detector", "-disable-spin-assume",
                               f"-mode={GENMC_MODE}", "-schedule-policy=arbitrary", "-nthreads=1", "-v1",
                               f"-random-budget={rounds}", f"-schedule-seed={seed}",
                               str(Path(ir).absolute())]
                    environment = os.environ
                else:
                    command = [str(Path(binary).absolute()), f"--strategy={LTEST_STRATEGY}",
                               "--wmm_enabled=false", f"--rounds={rounds}", f"--seed={seed}", "--"]
                    environment = ltest_env
                log = output / f"{name}-{tool}-{seed}{suffix}.log"
                return measure(tool, command, rounds, log, environment, args.sample_timeout)

            # Alternate execution order to reduce systematic warm-up effects.
            order = ("genmc", "ltest") if index % 2 else ("ltest", "genmc")
            sample = measure_sample(order, args.rounds, run, timed=not args.negative)
            samples.append({"seed": seed, **sample})

        result = {"samples": samples}
        results[name] = result
        if args.negative:
            print(f"{name:<20} see per-seed verdicts in benchmark.json")
        elif all(sample[tool]["status"] == "complete"
               for sample in samples for tool in ("ltest", "genmc")):
            result.update(round_summary(samples, "genmc"))
            ltest = statistics.median(sample["ltest"]["seconds"] for sample in samples)
            genmc_time = statistics.median(sample["genmc"]["seconds"] for sample in samples)
            result.update(ltest_seconds=ltest, genmc_seconds=genmc_time,
                          ltest_over_genmc=ltest / genmc_time)
            print(f"{name:<20} {ltest * 1000:12.1f} {genmc_time * 1000:12.1f} "
                  f"{round_columns(result, 'genmc'):>36} {ltest / genmc_time:11.2f}x")
        else:
            success = False
            print(f"{name:<20} see per-seed statuses in benchmark.json")
    report = {"rounds": args.rounds, "negative": args.negative,
              "ltest_strategy": LTEST_STRATEGY, "genmc_mode": GENMC_MODE, "cases": results}
    (output / "benchmark.json").write_text(json.dumps(report, indent=2) + "\n")
    return 0 if success or args.report_only else 1


if __name__ == "__main__":
    raise SystemExit(main())
