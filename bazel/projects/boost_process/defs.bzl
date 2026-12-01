"""Pinned boost_process build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "boost_process_cstring",
        srcs = ["//projects/boost_process:adapters/process_cstring.cpp", "frameworks/boost_test_main.cpp"],
        deps = ["@boost_process//:headers", ":boost_test_runtime"],
        rounds = 1,
        framework = "executable",
        app_args = ["--report_level=detailed", "--log_level=test_suite", "--color_output=no"],
    )

    native.cc_binary(
        name = "boost_process_cstring_native",
        srcs = ["//projects/boost_process:adapters/process_cstring.cpp", "frameworks/boost_test_main.cpp"],
        deps = ["@boost_process//:headers", ":boost_test_runtime"],
        testonly = True,
        tags = ["manual"],
    )
