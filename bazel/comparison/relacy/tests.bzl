"""Expose the Relacy release's CTest executables as Bazel tests."""

_CASES = {
    name: "test/" + name
    for name in [
        "atomic",
        "atomic_flag",
        "atomic_wait_notify",
        "cxx11_thread",
        "debug_info",
        "defaulted_debug_info",
        "main_test",
        "new_delete",
        "stdmutex_test",
        "with_std_overrides",
        "without_std_overrides",
    ]
} | {
    "cli_ws_deque": "example/cli_ws_deque/cli_ws_deque",
    "ntest": "test/ntest/ntest",
}

def register_tests():
    native.genrule(
        name = "build_relacy_suite",
        srcs = [
            "@relacy_source//:CMakeLists.txt",
            "@relacy_source//:sources",
        ],
        outs = ["bin/" + name for name in _CASES],
        cmd = """
            build=$$(mktemp -d)
            trap 'rm -rf "$$build"' EXIT
            cmake -G Ninja -S "$$(dirname "$(location @relacy_source//:CMakeLists.txt)")" -B "$$build" \\
                -DCMAKE_BUILD_TYPE=RelWithDebInfo -DCMAKE_CXX_COMPILER=clang++-19 \\
                -DCMAKE_CXX_STANDARD=20 -DRELACY_BUILD_TESTS=ON -DRELACY_BUILD_EXAMPLES=ON
            cmake --build "$$build" --parallel 4
        """ + "\n".join([
            'cp "$$build/%s" "$(location bin/%s)"' % (path, name)
            for name, path in _CASES.items()
        ]),
        tags = ["local", "manual"],
    )

    for name in _CASES:
        binary = ":bin/" + name
        native.sh_test(
            name = name,
            size = "medium" if name == "main_test" else "small",
            srcs = ["run.sh"],
            args = ["$(rootpath %s)" % binary],
            data = [binary],
            tags = ["local", "manual"],
        )

    native.test_suite(
        name = "relacy",
        tags = ["manual"],
        tests = [":" + name for name in _CASES],
    )

def register_comparisons():
    preload = "@ltest_sdk//:lib/ltest/libpreload_with_main.so"
    programs = [":workloads_relacy", ":workloads_ltest_instrumented", preload]
    for name, args in [
        ("comparison", []),
        ("atomic_wait_comparison", ["--fixture=atomic_wait_notify"]),
    ]:
        native.sh_test(
            name = name,
            size = "medium",
            timeout = "long",
            srcs = ["compare_workloads.py"],
            args = ["$(rootpath %s)" % label for label in programs] + args,
            data = programs + ["//comparison:timing.py", "@ltest_sdk//:files"],
            tags = ["exclusive", "manual"],
        )
