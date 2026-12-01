"""Pinned not_enough_standards build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "nes_thread_pool",
        srcs = ["@not_enough_standards//:tests/thread_pool_test.cpp"],
        deps = ["@not_enough_standards//:headers"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "nes_thread_pool_native",
        srcs = ["@not_enough_standards//:tests/thread_pool_test.cpp"],
        deps = ["@not_enough_standards//:headers"],
        testonly = True,
        tags = ["manual"],
    )
