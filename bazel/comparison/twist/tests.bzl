"""Build Twist's CMake tests and expose each executable as a Bazel test."""

_CROSS = ["cross_unit_" + group for group in [
    "assist", "fiber", "futex", "memory", "spin", "static", "std", "sure", "thread_local", "trace",
]]
_TWISTED = ["cross_unit_test"] + ["twisted_unit_" + group for group in [
    "fiber", "sure", "test", "trace",
]]
_SUITES = {
    "plain": _CROSS,
    "fault": _CROSS + _TWISTED + ["fault_stress_" + group for group in [
        "atomic_flag", "futex", "sleep_for",
    ]],
    "sim": _CROSS + _TWISTED + ["sim_" + group for group in [
        "abort", "abort_static", "assist", "det_check", "digest", "happens_before",
        "memory", "params", "rmw", "scheduler_coop", "scheduler_dfs", "scheduler_fair",
        "scheduler_replay", "spurious", "stat", "static", "thread_detach", "time", "write",
    ]],
}
_PAIRED = ["std", "futex", "spin", "static", "thread_local"]
_DEPS = {
    "BACKWARD": "twist_backward",
    "CATCH2": "twist_catch2",
    "FMT": "twist_fmt",
    "FUNCTION2": "twist_function2",
    "FUTEX_LIKE": "twist_futex_like",
    "GFLAGS": "twist_gflags",
    "JSON": "twist_json",
    "SPIN_WAIT": "twist_spin_wait",
    "SURE": "twist_sure",
    "SURE-STACK": "twist_sure_stack",
    "WHEELS": "twist_wheels",
}

def register_tests():
    plugin = "@ltest_sdk//:plugin"
    runtime = "@ltest_sdk//:lib/ltest/libruntime.so"
    preload = "@ltest_sdk//:lib/ltest/libpreload_with_main.so"
    test_targets = []
    for mode, cases in _SUITES.items():
        paired = ["pair_" + group for group in _PAIRED] if mode != "fault" else []
        inputs = ["@twist_source//:CMakeLists.txt", "@twist_source//:sources"]
        options = []
        for dependency, repo in _DEPS.items():
            if (mode == "sim" and dependency in ["FUTEX_LIKE", "SPIN_WAIT"]) or (mode != "sim" and dependency == "BACKWARD"):
                continue
            cmake_file = "@%s//:CMakeLists.txt" % repo
            inputs += [cmake_file, "@%s//:sources" % repo]
            options.append('-DFETCHCONTENT_SOURCE_DIR_%s="$$(realpath "$$(dirname "$(location %s)")")"' % (dependency, cmake_file))

        if mode == "plain":
            inputs += [plugin, runtime]
            options += [
                '-DLTEST_PLUGIN="$$(realpath "$(location %s)")"' % plugin,
                '-DLTEST_RUNTIME="$$(realpath "$(location %s)")"' % runtime,
            ]

        upstream = ["twist_tests_" + name for name in cases]
        native.genrule(
            name = "build_" + mode,
            srcs = inputs + ["CMakeLists.txt", "fixture_main.cpp", "rounds.cpp"],
            outs = ["bin/%s/%s" % (mode, name) for name in upstream + paired],
            tools = ["build.sh"],
            cmd = '$(location build.sh) %s "$(@D)/bin/%s" "$(location CMakeLists.txt)" ' % (mode, mode) +
                  '"$(location @twist_source//:CMakeLists.txt)" ' +
                  '"%s" %s %s' % (";".join(_PAIRED if paired else []), " ".join(options), " ".join(upstream + paired)),
            tags = ["local", "manual"],
        )

        mode_targets = []
        for case in cases:
            name = mode + "_" + case
            binary = ":bin/%s/twist_tests_%s" % (mode, case)
            native.sh_test(
                name = name,
                srcs = ["run.sh"],
                args = ["$(rootpath %s)" % binary],
                data = [binary],
                size = "medium",
                tags = ["local", "manual"],
            )
            mode_targets.append(":" + name)
        native.test_suite(name = mode, tests = mode_targets, tags = ["manual"])
        test_targets += mode_targets

    native.test_suite(name = "twist", tests = test_targets, tags = ["manual"])

    programs = [
        ":bin/%s/pair_%s" % (mode, group)
        for group in _PAIRED
        for mode in ["sim", "plain"]
    ]
    native.sh_test(
        name = "comparison",
        srcs = ["compare.py"],
        args = ["$(rootpath %s)" % label for label in [preload] + programs],
        data = programs + ["//comparison:timing.py", preload, "@ltest_sdk//:files"],
        size = "medium",
        timeout = "long",
        tags = ["exclusive", "manual"],
    )
