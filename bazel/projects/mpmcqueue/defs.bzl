"""Pinned mpmcqueue build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "rigtorp_mpmcqueue",
        srcs = ["@mpmcqueue//:src/MPMCQueueTest.cpp"],
        deps = ["@mpmcqueue//:headers"],
    )

    native.cc_binary(
        name = "concurrency_rigtorp_mpmcqueue_native",
        srcs = ["@mpmcqueue//:src/MPMCQueueTest.cpp"],
        deps = ["@mpmcqueue//:headers"],
        testonly = True,
    )
