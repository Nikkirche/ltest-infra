"""Pinned mqtt_cpp build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "mqtt_value_allocator",
        srcs = ["@mqtt_cpp//:test/unit/ut_value_allocator.cpp", "frameworks/boost_test_main.cpp"],
        deps = ["@mqtt_cpp//:headers", ":boost_test_runtime"],
        rounds = 1,
        framework = "executable",
        app_args = ["--report_level=detailed", "--log_level=test_suite", "--color_output=no"],
    )

    native.cc_binary(
        name = "mqtt_value_allocator_native",
        srcs = ["@mqtt_cpp//:test/unit/ut_value_allocator.cpp", "frameworks/boost_test_main.cpp"],
        deps = ["@mqtt_cpp//:headers", ":boost_test_runtime"],
        testonly = True,
        tags = ["manual"],
    )
