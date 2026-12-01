"""Pinned highwayhash build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "highwayhash_tasks",
        srcs = ["@highwayhash//:highwayhash/data_parallel_test.cc", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@highwayhash//:headers", "@googletest//:gmock"],
        discovery_deps = ["@highwayhash//:headers", "@googletest//:gmock"],
        case_filter = "DataParallelTest.TestRunTasks",
        rounds = 1,
        shard_count = 1,
    )
