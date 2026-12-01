"""Pinned seastar build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "seastar_fixed_buffer",
        srcs = ["@seastar//:tests/unit/circular_buffer_fixed_capacity_test.cc", "frameworks/boost_test_main.cpp"],
        deps = ["@seastar//:headers", ":boost_test_runtime"],
        rounds = 1,
        framework = "executable",
        app_args = ["--run_test=test_edge_cases", "--report_level=detailed", "--log_level=test_suite", "--color_output=no"],
    )

    native.cc_binary(
        name = "seastar_fixed_buffer_native",
        srcs = ["@seastar//:tests/unit/circular_buffer_fixed_capacity_test.cc", "frameworks/boost_test_main.cpp"],
        deps = ["@seastar//:headers", ":boost_test_runtime"],
        testonly = True,
        tags = ["manual"],
    )
