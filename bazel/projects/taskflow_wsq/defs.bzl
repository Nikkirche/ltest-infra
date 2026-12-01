"""Pinned taskflow_wsq build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_executable")
load(":concurrency.bzl", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "taskflow_wsq",
        srcs = ["@taskflow_wsq//:unittests/unittest_wsq.cpp"],
        deps = ["@taskflow_wsq//:headers"],
        app_args = ["1", "2"],
        strategies = [],
        rounds = 1,
        tags = ["manual"],
    )

    native.cc_binary(
        name = "taskflow_wsq_native",
        srcs = ["@taskflow_wsq//:unittests/unittest_wsq.cpp"],
        deps = ["@taskflow_wsq//:headers"],
        testonly = True,
        tags = ["manual"],
    )

    ltest_concurrency_programs(PROGRAMS)
