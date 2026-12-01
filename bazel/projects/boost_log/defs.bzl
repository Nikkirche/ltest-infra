"""Pinned boost_log build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "boost_log_once_blocks_native_library",
        srcs = ["@boost_log//:src/once_block.cpp"],
        deps = ["@boost_log//:headers", ":boost_test_runtime"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "boost_log_once_blocks_library",
        srcs = ["@boost_log//:src/once_block.cpp"],
        deps = ["@boost_log//:headers", ":boost_test_runtime"],
        copts = [],
        testonly = True,
    )

    ltest_executable(
        name = "boost_log_once_blocks",
        srcs = ["@boost_log//:test/run/util_once_block.cpp", "frameworks/boost_test_main.cpp"],
        deps = ["@boost_log//:headers", ":boost_test_runtime", ":boost_log_once_blocks_library"],
        rounds = 1,
        framework = "executable",
        app_args = ["--catch_system_errors=no", "--report_level=short", "--log_level=test_suite", "--color_output=no"],
    )

    native.cc_binary(
        name = "boost_log_once_blocks_native",
        srcs = ["@boost_log//:test/run/util_once_block.cpp", "frameworks/boost_test_main.cpp"],
        deps = ["@boost_log//:headers", ":boost_test_runtime", ":boost_log_once_blocks_native_library"],
        testonly = True,
        tags = ["manual"],
    )
