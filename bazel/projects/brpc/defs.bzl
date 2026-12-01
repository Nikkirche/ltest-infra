"""Pinned brpc build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "brpc_atomic_operations",
        srcs = ["@brpc//:test/atomicops_unittest.cc", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@brpc//:headers", "@googletest//:gmock"],
        discovery_deps = ["@brpc//:headers", "@googletest//:gmock"],
        case_filter = "*",
        rounds = 1,
        shard_count = 3,
    )
