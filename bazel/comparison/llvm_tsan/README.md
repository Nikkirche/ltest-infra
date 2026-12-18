# LLVM ThreadSanitizer corpus

Bazel fetches the LLVM 19.1.7 compiler-rt release and verifies its
[pinned archives](archives.sha256). The TSan target uses LLVM's CMake build
and original lit recipes, including their feature tests and FileCheck verdicts.
[Upstream TSan tests](https://github.com/llvm/llvm-project/tree/llvmorg-19.1.7/compiler-rt/test/tsan)

Run from the infra `bazel/` directory in the x86-64 Linux farm image built
with the LTest SDK under test.

```sh
bazel test //comparison/llvm_tsan:ltest
bazel test //comparison/llvm_tsan:ltest_barrier
bazel test //comparison/llvm_tsan:tsan
```

The LTest suite builds a binary per compiler variant and schedules each
distinct argument list as its own Bazel test. Native recipes differing only
in TSan options or FileCheck directives share the first matching RUN ordinal.
The generated inventory retains every native invocation. The farm runs one
PCT round at seed 1729 with a 30-second execution budget. For example, run
`//comparison/llvm_tsan:pie_test_cpp_pct` explicitly to select one case.
Use the farm's `--config=campaign` to distribute the LTest runs.

The `ltest_barrier` suite supplies LLVM's test-only rendezvous using futexes
and gives each test 90 seconds to accommodate the longer stress cases.
The [LTest exclusion list](ltest-exclusions.json) records cases that require
other compiler-rt symbols or failed the native baseline. The TSan suite
supplies the reference race verdicts.

The TSan target builds static and shared TSan, TSan unit tests, and
TSan-instrumented libc++. Bazel retains `native-static.json`,
`native-dynamic.json`, and their logs as undeclared test outputs. The shared
run passes `-shared-libsan` to select the shared library.

If Docker blocks TSan's `ADDR_NO_RANDOMIZE` call, fetch the inputs with
`bazel fetch //comparison/llvm_tsan:tsan` first. Reuse that Bazel cache in a
network-isolated container with `--cap-drop ALL --security-opt seccomp=unconfined`
and run `setarch x86_64 -R bazel test //comparison/llvm_tsan:tsan`.

To regenerate [cases.bzl](cases.bzl), pass the extracted compiler-rt release
directory and a matching native static report to the generator in the farm
image. It keeps standalone recipes that passed native TSan on x86-64 Linux,
preserving their compiler flags, link flags, and arguments.

```sh
python3 -B comparison/llvm_tsan/generate_cases.py /path/to/compiler-rt /path/to/native-static.json
```
