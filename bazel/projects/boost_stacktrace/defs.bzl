"""Pinned boost_stacktrace build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "boost_stacktrace_numbers",
        srcs = ["@boost_stacktrace//:test/test_num_conv.cpp"],
        deps = ["@boost_stacktrace//:headers"],
        rounds = 1,
    )

    native.cc_binary(
        name = "boost_stacktrace_numbers_native",
        srcs = ["@boost_stacktrace//:test/test_num_conv.cpp"],
        deps = ["@boost_stacktrace//:headers"],
        testonly = True,
        tags = ["manual"],
    )
