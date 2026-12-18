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
