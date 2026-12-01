"""Pinned boost_fiber build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "boost_fiber_native_library",
        srcs = ["@boost_fiber//:sources"],
        deps = ["@boost_fiber//:headers"],
        copts = ["-DBOOST_FIBERS_SOURCE"],
        testonly = True,
    )

    ltest_cc_library(
        name = "boost_fiber_library",
        srcs = ["@boost_fiber//:sources"],
        deps = ["@boost_fiber//:headers"],
        copts = ["-DBOOST_FIBERS_SOURCE"],
        testonly = True,
    )

    [
        ltest_executable(
            name = "boost_fiber_barrier_" + mode,
            srcs = ["@boost_fiber//:test/test_barrier_" + mode + ".cpp", "frameworks/boost_test_main.cpp"],
            deps = [":boost_fiber_library", ":boost_test_runtime"],
            app_args = ["--catch_system_errors=no", "--report_level=short", "--log_level=test_suite"],
            rounds = 20,
        )
        for mode in ["post", "dispatch"]
    ]

    [
        native.cc_binary(
            name = "boost_fiber_barrier_" + mode + "_native",
            srcs = ["@boost_fiber//:test/test_barrier_" + mode + ".cpp", "frameworks/boost_test_main.cpp"],
            deps = [":boost_fiber_native_library", ":boost_test_runtime"],
            testonly = True,
            tags = ["manual"],
        )
        for mode in ["post", "dispatch"]
    ]

    [
        ltest_executable(
            name = "boost_fiber_" + suite + "_" + mode,
            srcs = ["@boost_fiber//:test/test_" + suite + "_" + mode + ".cpp", "frameworks/boost_test_main.cpp"],
            deps = [":boost_fiber_library", ":boost_test_runtime"],
            app_args = ["--catch_system_errors=no", "--report_level=short", "--log_level=test_suite"],
            rounds = 20,
        )
        for suite in ["promise", "packaged_task", "fss"]
        for mode in ["post", "dispatch"]
    ]
