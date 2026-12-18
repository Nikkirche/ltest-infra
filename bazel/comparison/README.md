# Upstream comparison suites

Pinned test suites from existing concurrency tools live here, one directory
per suite. Each integration documents how to run its upstream harness and
exercise compatible cases with LTest.

- [LLVM ThreadSanitizer](llvm_tsan/README.md)
- [GenMC](genmc/README.md)
- [Relacy](relacy/README.md)
- [Twist](twist/README.md)

## GitHub Actions

Run **Comparison benchmarks** manually and select `all` to run GenMC,
LLVM TSan, Relacy, and Twist in separate jobs. Select `genmc` for the full paired
benchmark, `smoke` for a three-round GenMC baseline, `llvm-tsan` for both
TSan comparison targets, `man-pages` for the [libc and Linux API examples](../man-pages/README.md),
`relacy` for Relacy, or `twist` for the upstream
Twist suite and paired LTest benchmark. The jobs build the same revision of
the selected `ITMO-PTDC-Team/LTest` branch. The workflow summary shows per-workload
timings, ratios, and verdicts. Raw JSON reports and logs are available as
downloadable artifacts.

Each job builds its images and Bazel test targets before running them on the
same runner. The native LLVM TSan reference harness builds compiler-rt before
running lit. The summary keeps reported mismatches and execution errors
visible without changing the test command’s exit status. The summary checks the selected Bazel targets,
GenMC batch membership and report completeness independently of verdicts.

## Test summaries

Each GenMC, Relacy and Twist comparison counts a workload once per tool.
If the full runs disagree across seeds, the test counts as mixed. A match
requires the expected verdict in every sample, including tests designed
to find a failure. The one-round timing runs do not affect these counts.

The timing table gives each paired test equal weight across all batches.
It shows each tool's median, the median of the individual LTest/reference
ratios, and how often each tool was faster. Ties count for neither tool.
Startup comparisons use tests with a valid round ratio and positive startup
estimates for both tools. LLVM TSan reports LTest, static and dynamic test
counts separately because the inventories differ.

## Round cost

GenMC, Relacy and Twist run the full budget N (default 1,000) first. When
both tools finish a sample, each runs once more for one round with the same
settings and seed where supported. The same timeout applies to each process.
Expected failures and single-round budgets skip this extra run.

For each sample, the estimated cost per additional round is
`(T(N) - T(1)) / (N - 1)`. The startup estimate is `T(1) - round_cost` and
includes any extra work done on the first round. Both estimates assume
roughly constant cost per additional round. The report takes the median of
each estimate across samples, then divides the LTest median by the reference
median. Short smoke runs can be dominated by timing noise.

The JSON retains the full invocation times, verdicts and `ltest_over_<tool>`
ratios. Each timed run adds a `one_round` record with a separate log.
The `ltest_over_<tool>_round` ratio requires every pair to finish and both
median round costs to be positive. Nonpositive estimates remain in the JSON
and appear as noise in the summary. Baseline outcomes do not change the
full-run verdict.

## Automatic runs

Each branch push to `ITMO-PTDC-Team/LTest` runs the four automatic suites for the pushed tip.
Linux man-pages stays manual until the SDK exit interception fix is available.
The `trigger-benchmarks.yaml` workflow sends the branch and commit SHA in a
`ltest-push` repository dispatch. All jobs use that SHA even if the branch
moves while the run is queued. Tags and branch deletions are ignored.

Deploy `benchmarks.yml` on the default branch of `Nikkirche/ltest-infra`.
In LTest, set the Actions secret `LTEST_INFRA_DISPATCH_TOKEN` to a fine-grained
token with Contents write access limited to `Nikkirche/ltest-infra`. The relay
must be present on each LTest branch that should trigger benchmarks.

Manual runs still resolve the selected branch at launch. The legacy
`ltest-master-updated` dispatch still runs the current master branch.
