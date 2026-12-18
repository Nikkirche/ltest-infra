# GenMC corpus

Bazel pins GenMC 0.20.0 by archive checksum. The test tree contains 436
correct, 139 wrong, and 134 cooking C and C++ source variants. The
[inventory](corpus.bzl) also records standalone cooking inputs, Relinche
clients and specifications, and GenMC's implementation unit-test files.
[Upstream release](https://github.com/MPI-SWS/genmc/tree/v0.20.0/tests)

From the infra `bazel/` directory, build the x86-64 farm base with the SDK
under test, then build the GenMC image with its private C++23 standard
library and `bc`. The [farm setup](../../README.md#run) describes how to
select the LTest source checkout.

```sh
docker compose build worker-1
docker build -t ltest-genmc:local comparison/genmc

genmc_bazel() {
    docker run --rm -v "$PWD:/workspace" -v ltest-genmc-cache:/root/.cache/bazel \
        ltest-genmc:local "$@"
}

genmc_bazel test //comparison/genmc:genmc
genmc_bazel test //comparison/genmc:genmc_supplemental --keep_going
genmc_bazel test //comparison/genmc:ltest
genmc_bazel test //comparison/genmc:benchmark --nocache_test_results \
  --test_output=all --nozip_undeclared_test_outputs
```

- `genmc` runs the upstream fast regression driver, including expected
  execution counts and bug verdicts under RC11, IMM, and ARMv8. Add
  `--test_arg=--full` for the driver's full run.
- `genmc_supplemental` runs the upstream WEARD and Relinche drivers, GenMC's
  implementation unit tests, and archived LAPOR, cooking, and negative
  filesystem and SAVER recipes. Each suite is also a `genmc_<suite>` target.
  The archived recipes can fail on this release. GenMC 0.20.0 rejects
  `-lapor` and removed the filesystem persistence options and SAVER helping
  annotations used by those fixtures. The cooking target uses the available
  RC11 and IMM modification-order recipes. LKMM and cooking inputs without
  those recipes remain in the inventory.
- `ltest` instruments the upstream C sources and runs one PCT round per
  build for 181 cases.
- `benchmark` compares 494 build configurations. It runs the 31-build
  `benchmark_baseline`, the remaining compatible correct inputs in
  `benchmark_corpus_*`, and the experimental and negative safety inputs in
  `benchmark_cooking` and `benchmark_negative`. The inventory records exclusions
  and deduplicates compiler flags shared across model-specific recipes.

Both tools use Clang 19 with `-O0` and shared workload defines. Each sample
requests 1,000 randomized executions with one executor and a 30-second timeout
at one of three fixed seeds. GenMC uses randomized scheduling in SC mode with
its spin-loop-to-assumption pass disabled. LTest uses random scheduling with WMM disabled.
Full invocation times include startup and GenMC's IR preparation. Compilation
happens before timing. A [paired one-round run](../README.md#round-cost)
estimates recurring costs separately. The schedulers can visit different
traces within the execution budget.

See [Round and thread costs](lifecycle-costs.md) for measurements of the
empty-round and fresh-thread overhead on minimal workloads.

Each batch writes `benchmark.json` and per-seed logs under
`bazel-testlogs/comparison/genmc/<target>/test.outputs/`. Ratios require both
tools to complete the budget at all three seeds. Negative safety cases
record both verdicts. Use `--test_arg=--rounds=3` and
`--test_arg=--sample-timeout=2` for a short validation run.

Regenerate the inventory in the GenMC image with the pinned GenMC archive
extracted and the LTest SDK installed.

```sh
python3 comparison/genmc/generate_corpus.py /path/to/genmc-0.20.0
```
