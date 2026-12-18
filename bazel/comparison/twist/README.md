# Twist corpus

Bazel pins Twist at `407b44e` and pins its CMake dependencies. Build and run
in the standard x86-64 farm image from the infra `bazel/` directory.
[Upstream source](https://gitlab.com/Lipovsky/twist/-/tree/407b44e51a9d53c9fd5cbada08ada7a4a1cf029d)

```sh
bazel test //comparison/twist:twist --keep_going
bazel test //comparison/twist:comparison --test_output=all \
  --test_timeout=4500 --nozip_undeclared_test_outputs --test_arg=--report-only
```

The upstream target runs all 62 CTest executable registrations under
`tests/` across the plain (10), fault injection (18), and isolated simulation
(34) builds. The mode targets are `:plain`, `:fault`, and `:sim`. Builds use
Clang 19 with libc++, keep assertions and
enable standard-library atomic wait in all three modes. Fault mode injects
before and after synchronization operations. Simulation mode uses Sure with
exception context switching disabled. These runs cover the upstream test
tree. Upstream example and demo programs are outside the suite.
The reference simulator tests compile at `-O0` so allocation and lifetime
checks observe the original calls. The paired fixtures and runtimes use `-O2`.

## Paired PCT comparison

The paired benchmark uses upstream cross-runtime fixtures from the standard
library, futex, spin wait, static storage, and thread-local storage groups.
The paired driver uses Wheels registrations and assertions. It runs one
fixture at a time with the process timeout supplied by the benchmark. The Twist
side runs its PCT scheduler at depth 5. The pinned Twist source is patched to
initialize the PCT scheduler from the configured seed. LTest uses its own PCT
depth progression and builds the same fixture sources against Twist's plain
backend with the LTest LLVM pass. The plain backend uses the system C++ primitives
and native futexes. Fixture bodies, worker counts, and assertions are shared.
LTest's weak-memory model is enabled for the atomic and futex fixtures.
The benchmark preloads libstdc++ alongside the SDK to keep its C++ guard
initialization from recursing through libc++abi and the pthread interceptor.
The other cross-runtime groups and all simulator-specific or fault-injection
tests run through the upstream target.

The default budget is 1,000 randomized executions per workload and three
samples per tool, using seeds 1729–1731. Total times include process startup.
A [paired one-round run](../README.md#round-cost) estimates recurring cost
for each seed. The engines have different scheduling, fault injection, and time
models. A matching seed picks a repeatable run within each engine.
The exclusions include a compile-only check, atomic debug checks that require
Twist's fault support, and two semaphore stress fixtures that use 128
iterations per worker in simulation and 123,456 in the plain backend. All run
in their upstream suites.

Use `--test_arg=--fixture=std` or
`--test_arg=--case=std/StdThread.Join` to select workloads. Use
`--test_arg=--rounds=20 --test_arg=--samples=1` for a quick pass. The JSON
report records the scheduler, timings, verdicts, process exit codes, and unpaired cases.
The assertion verdict includes failures reported by the fixture's own
assertions. Logs and `comparison.json` are in Bazel's undeclared test outputs.
`--report-only` collects differences while letting the Bazel test pass.
