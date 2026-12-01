# Add an upstream integration

Keep build recipes, source overlays and consumer bridges in `projects/<archive>/`.
Follow the [layout guide](../projects/README.md) for registration and regeneration.
The examples below belong inside that project's `project_targets()` function;
load their macros from `//rules:ltest.bzl`. Commands run from this repository's
`bazel/` directory.

First identify concurrency code in the pinned product sources: worker/task
execution, synchronization, atomic shared-state management or deliberate TLS
state isolation. Record the source file and implementation location in
[concurrency policy](concurrency-policy.md). Examples, benchmarks, framework engines,
vendored libraries and formatting/serialization of atomic values do not qualify
an otherwise sequential project. A nonqualifying archive may remain only with
a documented dependency path to a retained project. Respect the requested star
cutoff; functional-only test coverage must be identified separately.

Register a pinned `http_archive` in `MODULE.bazel` and supply a BUILD
overlay exposing its headers and test sources, as with Taskflow. Then add
one declaration per existing doctest executable:

```starlark
ltest_doctest(
    name = "another_suite",
    srcs = ["@another_project//:tests/concurrent.cpp"],
    deps = ["@another_project//:headers"],
    shard_count = 16,
)
```

Individual framework cases are discovered at execution time; adding a
case to an existing executable needs no new target or case list.
The native discovery companion and instrumented executable compile the
same sources. Cases use stable file ordering and ordinal
selection, including duplicate names and names containing commas or
wildcards. Skipped cases stay skipped. For additional sources and compiled
libraries, declare the complete build graph and instrument the code whose
scheduling LTest should control.

For standalone assertion-based tests with their own `main`, use:

```starlark
ltest_executable(
    name = "another_stress_test",
    srcs = ["@another_project//:src/QueueTest.cpp"],
    deps = ["@another_project//:headers"],
    rounds = 1,  # Default: 20. Keep the upstream workload unchanged.
)
```

This runs the whole executable once per exploration round and reports it
as one JUnit case. It has no native discovery companion or case sharding;
Bazel distributes separate seeds across workers. New
assertion blocks inside the executable need no registration.
For a vendored Catch2 v2 runner, use `framework = "catch2-v2"` and
`app_args = ["--reporter=xml", "--use-colour=no"]`. It retains whole-program
reporting and checks that every exploration round ran at least one native
case; an unmatched filter becomes an infrastructure error.

For GoogleTest use `ltest_gtest`, for Catch2 v3 use `ltest_catch2`, and for
the moodycamel harnesses use `ltest_minitest`. Acutest uses `ltest_acutest`. These take `srcs`, `deps`,
`case_filter`, `shard_count`, `rounds` and `strategies` (default `["pct"]`).
An empty `strategies = []` keeps a profile build-only. Supply the existing
test main, or the small Catch2 main in `frameworks/`. Compile framework
engines normally and put consumer tests/library sources in `srcs` so the
LTest plugin instruments them. For example:

```starlark
ltest_gtest(
    name = "another_queue",
    srcs = ["@another_project//:tests/main.cpp", "@another_project//:tests/queue.cpp"],
    deps = ["@another_project//:headers", "@googletest//:gtest"],
    shard_count = 8,
)
```

GoogleTest uses its native filter syntax; disabled tests stay disabled.
Catch2 uses its native test specifications and ordinal shard selection.
Both adapters prevent framework-level Bazel sharding from selecting cases
a second time and reject successful runs with the wrong case selection.
Catch2 XML trims ASCII whitespace around case names; discovery names and
ordinal selection retain the original names.
Minitest and Acutest accept comma-separated name globs, with `!glob` exclusions.
Acutest runs with its own subprocess mode disabled and verifies one native
TAP result per LTest round. Its original runner can be compiled normally
with `main` renamed and called by `frameworks/acutest_main.cpp`.
`app_args` on minitest/standalone declarations forwards existing program
options, such as ConcurrentQueue's `--iterations 1`.
Compiled consumer libraries can use `ltest_cc_library` and be shared by
multiple test executables; their implementation sources are then
instrumented once rather than rebuilt inside every suite. A native
discovery companion must link native versions of any compiled libraries.
For `ltest_doctest`, `ltest_gtest` and `ltest_catch2`, pass those libraries through
`discovery_deps`; `deps` supplies the instrumented consumer libraries.
See `pthreadpool_c` for a C implementation shared with its C++ tests.

Use `ltest_prebuilt_suite` to reuse an already instrumented executable and
native discovery companion for another filter or schedule profile. Set
`binary`, `discovery`, `framework` and the usual strategy/shard/round fields.
This avoids recompiling the same programs for each profile; it does not
instrument binaries itself. `libcuckoo_resize` and `libcuckoo_user_exceptions` are examples.

CTest and other runners need their own discovery/selection adapter for
individual case reporting. Non-Bazel projects
still need an overlay or, for their existing CMake build,
[rules_foreign_cc](https://github.com/bazel-contrib/rules_foreign_cc).
Bazel does not discover arbitrary repositories or infer how to build them.
