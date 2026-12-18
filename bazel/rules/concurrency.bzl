"""Shared registration of reviewed upstream concurrency programs and profiles."""

load(":ltest.bzl", "ltest_cc_library", "ltest_prebuilt_suite")

def ltest_program_pair(name, srcs, deps, native_deps = None, copts = []):
    """Build original sources with and without LTest instrumentation."""
    native.cc_binary(
        name = name + "_native",
        srcs = srcs,
        deps = deps if native_deps == None else native_deps,
        copts = copts,
        testonly = True,
    )
    ltest_cc_library(
        name = name + "_objects",
        srcs = srcs,
        deps = deps,
        copts = copts,
        alwayslink = True,
        testonly = True,
    )
    native.cc_binary(
        name = name + "_instrumented",
        deps = [":" + name + "_objects", "@ltest_sdk//:runtime"],
        linkopts = ["-pthread", "-Wl,--export-dynamic"],
        testonly = True,
    )

def ltest_concurrency_programs(programs):
    """Register a project's reviewed program descriptions."""
    for program in programs:
        ltest_program_pair(
            name = program["name"],
            srcs = program["srcs"],
            deps = program["deps"],
            native_deps = program.get("native_deps"),
            copts = program.get("copts", []),
        )

def ltest_concurrency_profiles(profiles):
    """Register unchanged workload settings, including currently failing cases."""
    for profile in profiles:
        ltest_prebuilt_suite(
            name = profile["name"],
            binary = profile["binary"],
            discovery = profile["discovery"],
            framework = profile["framework"],
            case_filter = profile["case_filter"],
            completion_markers = profile.get("completion_markers", []),
            upstream_cases = profile.get("upstream_cases", []),
            upstream_boost_cases = profile.get("upstream_boost_cases", []),
            app_args = profile.get("app_args", []),
            shard_count = profile["shard_count"],
            rounds = profile["rounds"],
            execution_timeout = profile["execution_timeout"],
            timeout = "long",
            tags = ["concurrency-expansion"],
        )
