# Rust regressions

These local workloads use the farm's installed LTest SDK and shared test
adapter. Rust 1.85.1 and LLVM/Clang/LLD 19 are pinned in the existing farm image.
Cargo's LLVM linker-plugin support runs `ltest-yield,mainreplacer` in LLD.
The configuration is installed once at `/opt/ltest/rust/config.toml`.

From this repository's `bazel/` directory, with `LTEST_SOURCE_DIR` set as in
[the farm guide](../../README.md):

```sh
docker build --network host --build-context ltest-source="$LTEST_SOURCE_DIR" \
  -f Dockerfile -t ltest-buildfarm:rust .
docker run --rm -v "$PWD:/workspace" \
  -v ltest-bazel_bazel:/root/.cache/bazel -w /workspace \
  ltest-buildfarm:rust test //tests/rust:native --nocache_test_results
docker run --rm -v "$PWD:/workspace" \
  -v ltest-bazel_bazel:/root/.cache/bazel -w /workspace \
  ltest-buildfarm:rust test //tests/rust:all_schedulers \
  --runs_per_test=2 --test_arg=--seed=1729 --nocache_test_results
```

The native suite has 13 controls. The scheduled suite has 59 profiles across
RR, PCT, random, and TLA; two runs select seeds 1729 and 1730. The 15 PCT
profiles join the default campaign. Other schedulers and native controls are
manual targets. These internal regressions are separate from the upstream
project catalog and its profile counts.

For one case, use `//tests/rust:mutex_pct`. Normal farm sharding, caching,
remote execution settings, and `bazel-testlogs` artifacts apply. Cargo build
actions use `--frozen` and fresh temporary directories. Their inputs include
the Rust sources, lockfile, SDK libraries, and vendored dependencies; Bazel
owns cache invalidation. No compiler wrapper or archive rewriting is used.

The workloads cover spawn/join, unsupported stack-attribute queries, mutexes,
condition variables, read/write locks, park/unpark, barriers, channels, TLS
cleanup, worker panics, poisoning, and detached workers. Positive runs require
a completion marker for every round. TLA can exhaust its schedules early.
For TLA the adapter requires SDK success and one to the requested number of
markers. The manifest records the observed count in `completed_rounds`.
The broken dependency-crate counter must produce a verified assertion failure.
The forced lock-order deadlock must produce a verified deadlock. The runtime's `--expect_failure` handles failure
expectations; the shared adapter verifies the exact failure class. Bounded
TLA runs do not require finding the counter bug.

The Crossbeam smoke workload pins `crossbeam-queue` 0.3.12 and
`crossbeam-utils` 0.8.23 in `crossbeam/Cargo.lock`. The image uses `cargo vendor`
once to provide those dependencies for offline actions. This is a concurrent
`ArrayQueue` consumer, not the upstream crate's complete test suite.

This support explores schedules with assertions and deadlock checks. Prebuilt
standard-library code and native dependencies remain opaque. Rust libtest,
async executors, weak-memory exploration, and linearizability bindings remain
separate work.

Scheduled `pthread_getattr_np` queries return `ENOTSUP`. Rust can still start
threads, but skips its stack-overflow guard-address diagnosis. Boost's guarded
fiber stacks remain in use. The stack-attribute regression expects `ENOTSUP`
when scheduled and validates actual stack bounds in the native control.

The 2026-11-03 Docker run passed all 13 native controls and all 118 scheduled
runs. Artifacts confirmed 368 completed positive attempts, six expected
assertion failures, and eight expected deadlocks. The 36 shared adapter tests
and two existing C++ profiles also passed. All 2,033 retained Bazel rules and
508 retained test labels kept their execution settings; the shared runner's
new optional checks default to disabled.
