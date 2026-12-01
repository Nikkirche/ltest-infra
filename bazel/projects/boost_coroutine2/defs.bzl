"""Pinned boost_coroutine2 build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "boost_coroutine2_api",
        srcs = ["@boost_coroutine2//:test/test_coroutine.cpp", "frameworks/boost_test_main.cpp"],
        deps = ["@boost_coroutine2//:headers", ":boost_test_runtime"],
        rounds = 1,
        framework = "executable",
        app_args = ["--catch_system_errors=no", "--report_level=short", "--log_level=test_suite", "--color_output=no"],
    )

    native.cc_binary(
        name = "boost_coroutine2_api_native",
        srcs = ["@boost_coroutine2//:test/test_coroutine.cpp", "frameworks/boost_test_main.cpp"],
        deps = ["@boost_coroutine2//:headers", ":boost_test_runtime"],
        testonly = True,
        tags = ["manual"],
    )
