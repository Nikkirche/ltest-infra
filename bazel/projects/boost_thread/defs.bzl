"""Pinned boost_thread build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable", "ltest_prebuilt_suite")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_cc_library(
        name = "boost_thread_library",
        srcs = ["@boost_thread//:sources"],
        deps = ["@boost_thread//:headers"],
        copts = ["-DBOOST_THREAD_BUILD_LIB=1"],
        testonly = True,
    )

    [
        ltest_executable(
            name = "boost_thread_" + suite,
            srcs = ["@boost_thread//:test/test_" + suite + ".cpp"],
            deps = [":boost_thread_library"],
            rounds = 20,
            strategies = [] if suite == "latch" else ["pct"],
        )
        for suite in ["barrier", "barrier_void_fct", "barrier_size_fct", "latch", "completion_latch"]
    ]

    [
        ltest_executable(
            name = "boost_thread_" + suite,
            srcs = ["@boost_thread//:test/test_" + suite + ".cpp", "frameworks/boost_test_main.cpp"],
            deps = [":boost_thread_library", ":boost_test_runtime"],
            app_args = ["--catch_system_errors=no", "--report_level=short", "--log_level=test_suite"],
            rounds = 20,
        )
        for suite in ["thread_exit", "thread_id", "thread_launching", "move_function"]
    ]

    native.cc_library(
        name = "boost_thread_native_library",
        srcs = ["@boost_thread//:sources"],
        deps = ["@boost_thread//:headers"],
        copts = ["-DBOOST_THREAD_BUILD_LIB=1"],
        testonly = True,
        tags = ["manual"],
    )

    [
        native.cc_binary(
            name = "boost_thread_" + suite + "_native",
            srcs = ["@boost_thread//:test/test_" + suite + ".cpp"],
            deps = [":boost_thread_native_library"],
            testonly = True,
            tags = ["manual"],
        )
        for suite in ["latch", "completion_latch"]
    ]

    ltest_prebuilt_suite(
        name = "boost_thread_latch_probe",
        binary = ":boost_thread_latch_instrumented",
        discovery = ":boost_thread_latch_instrumented",
        framework = "executable",
        rounds = 20,
        tags = ["manual"],
    )

    ltest_executable(
        name = "boost_thread_once",
        srcs = ["@boost_thread//:test/test_once.cpp", "frameworks/boost_test_main.cpp"],
        deps = [":boost_thread_library", ":boost_test_runtime"],
        app_args = ["--catch_system_errors=no", "--report_level=short", "--log_level=test_suite"],
        rounds = 20,
    )

    ltest_concurrency_programs(PROGRAMS)

    ltest_concurrency_profiles(PROFILES)
