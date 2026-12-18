# Relacy corpus

Bazel pins [Relacy v0.1.0](https://github.com/dvyukov/relacy/tree/v0.1.0)
by archive checksum. The suite runs all 13 executables registered by the
[upstream CMake build](https://github.com/dvyukov/relacy/blob/v0.1.0/CMakeLists.txt),
including its work-stealing deque example. Each executable keeps its upstream
schedules, iteration counts, and expected verdicts. Other source examples
and legacy test files remain in the pinned archive.

Run in the standard x86-64 farm image from the infra `bazel/` directory.
The [farm setup](../../README.md#run) builds the image with Clang 19.

```sh
bazel test //comparison/relacy:relacy --keep_going
```

Individual executables are also Bazel test targets. For example, run
`//comparison/relacy:atomic_wait_notify` for the C++20 atomic wait tests.

## LTest comparison

```sh
bazel test //comparison/relacy:comparison --test_output=all \
  --test_arg=--report-only
```

The paired driver uses upstream worker bodies and assertions for 66 cases
in the farm build.

| Fixture | Cases in the farm build |
| --- | ---: |
| `atomic_wait_notify.cpp` | 21 |
| `atomic_flag.cpp` | 5 |
| `cxx11_thread.cpp` | 3 |
| `stdmutex.cpp` | 1 |
| `main_test` memory ordering and weak compare exchange | 17 |
| `main_test` POSIX threads, mutexes, and semaphores | 4 |
| `main_test` C++ mutexes and condition variables | 7 |
| `main_test` Linux futexes | 4 |
| `main_test` dynamic threads and TLS | 4 |

The Relacy driver runs `rl::simulate`. The LTest driver launches workers with
`std::thread` and uses the system C++ and POSIX libraries. It removes Relacy's
source-location arguments and maps `rl::var<int>` and `VAR_T(int)` to plain
`int`. The thread-move case joins its final thread after the upstream
assertions to satisfy the standard library's destructor contract.
The C++ condition-variable adapter adopts the fixture's held mutex for
the wait. The two IRIW cases store each worker's observation separately in
LTest and sum them after join.

Use `//comparison/relacy:atomic_wait_comparison` for the atomic-wait subset,
`--test_arg=--fixture=atomic_flag` for a source group, or
`--test_arg=--case=unique_lock_basic` for an individual workload. The
`stdmutex.cpp` scoped-lock case is gated by the upstream feature macro, which
is disabled in Relacy's farm build. The POSIX subset covers thread creation
and join, mutexes, read/write locks, and semaphores.

By default both engines get a budget of 1,000 randomized executions per case
and three samples. LTest uses seeds 1729 through 1731. WMM is
enabled for the memory-order and weak compare-exchange fixtures and disabled
for the others. Total times include process startup. The
[round cost](../README.md#round-cost) uses a separate one-round invocation
for each completed pair. Relacy uses its own iteration sequence. The
driver records expected outcome witnesses, expected assertions, and deadlocks
as separate verdicts. Timeouts and unexpected outcomes
are recorded in `comparison.json` and the per-sample logs in Bazel's
undeclared test outputs. The atomic-wait target writes
`atomic-wait-comparison.json`. `--report-only` collects mismatches without
failing the Bazel test.

In farm validation, 59 of 66 cases matched on all three seeds at 100 rounds.
Three of the seven disagreements matched when rerun at 1,000 rounds. Relacy
found the notify-before-store deadlock and three spurious weak-CAS outcomes
that LTest did not find within that budget.

## Relacy-only cases

The 65 remaining simulation cases run under `:relacy`. They include the
Windows and .NET models, fence and data-race checks, mutex misuse and lifetime
oracles, simulated timeouts and interruptions, and scheduler-specific
livelock checks. The upstream CTest registry also includes three build checks
for Relacy's headers and debug metadata.
