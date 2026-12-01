"""Pinned pistache build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "pistache_typeid",
        srcs = ["@pistache//:tests/typeid_test.cc", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@pistache//:headers", "@googletest//:gmock"],
        discovery_deps = ["@pistache//:headers", "@googletest//:gmock"],
        case_filter = "*",
        rounds = 1,
        shard_count = 1,
    )
