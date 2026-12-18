"""Build one LLVM test variant and register its LTest invocations."""

load("//rules:ltest.bzl", "ltest_executable", "ltest_prebuilt_suite")

def ltest_case(source, copts = None, linkopts = [], runs = [[]], build = 0, barrier = False):
    name = source.replace("/", "_").replace(".", "_").replace("-", "_")
    if build:
        name = "%s_build_%d" % (name, build)
    if copts == None:
        copts = ["-std=c++11", "-O1"] if source.endswith(".cpp") else ["-O1"]

    tags = ["manual"]
    ltest_executable(
        name = name,
        srcs = ["@llvm_tsan_source//:test/tsan/" + source],
        deps = ["@llvm_tsan_source//:test_headers"] + ([":testonly_barrier"] if barrier else []),
        copts = ["-Wall", "-msse4.2", "-gline-tables-only"] + copts,
        linkopts = linkopts,
        strategies = [],
        tags = tags,
    )

    binary = ":" + name + "_instrumented"
    tests = []
    for index, args in enumerate(runs, 1):
        # Keep the original RUN ordinals in cases.bzl. TSan options and
        # FileCheck prefixes can leave multiple identical LTest commands.
        if args in runs[:index - 1]:
            continue
        run = name if len(runs) == 1 else "%s_run_%d" % (name, index)
        ltest_prebuilt_suite(
            name = run,
            binary = binary,
            discovery = binary,
            framework = "executable",
            rounds = 1,
            app_args = args,
            execution_timeout = 90 if barrier else 30,
            tags = tags,
        )
        tests.append(":" + run + "_pct")
    return tests
