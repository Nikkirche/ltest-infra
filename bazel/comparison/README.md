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
TSan comparison targets, `relacy` for Relacy, or `twist` for the upstream
Twist suite and paired LTest benchmark. The jobs build the same revision of
`LilClown/LTest:llvm-connection`. The workflow summary shows per-workload
timings, ratios, and verdicts. Raw JSON reports and logs are available as
downloadable artifacts.

Each job builds its images and Bazel test targets before running them on the
same runner. The native LLVM TSan reference harness builds compiler-rt before
running lit.

The workflow also accepts the `ltest-master-updated` repository dispatch, which
runs all four jobs. Once the benchmark workflow is on this repo's
default branch, put the relay below in `ITMO-PTDC-Team/LTest` under
`.github/workflows/`. Set its `LTEST_INFRA_DISPATCH_TOKEN` secret to a
fine-grained token with Contents write access to `Nikkirche/ltest-infra`.

```yaml
name: Trigger comparison benchmarks
on:
  push:
    branches: [master]
permissions: {}
jobs:
  dispatch:
    runs-on: ubuntu-24.04
    env:
      GH_TOKEN: ${{ secrets.LTEST_INFRA_DISPATCH_TOKEN }}
    steps:
      - run: |
          jq -n --arg sha "$GITHUB_SHA" \
            '{event_type: "ltest-master-updated", client_payload: {master_sha: $sha}}' |
            gh api repos/Nikkirche/ltest-infra/dispatches --input -
```
