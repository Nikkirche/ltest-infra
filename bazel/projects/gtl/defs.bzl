"""Pinned gtl build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "gtl_parallel_map",
        srcs = [
            "@gtl//:tests/phmap/parallel_flat_hash_map_test.cpp",
            "@googletest//:googletest/src/gtest_main.cc",
        ],
        deps = ["@gtl//:headers", "@googletest//:gmock"],
        case_filter = ":".join([
            "ParallelFlatHashMap.ConcurrencyCheck",
            "ParallelFlatHashMap.IfContains",
            "ParallelFlatHashMap.ModifyIf",
            "ParallelFlatHashMap.TryEmplaceL",
            "ParallelFlatHashMap.LazyEmplaceL",
            "ParallelFlatHashMap.EraseIf",
            "ParallelFlatHashMap.ForEach",
        ]),
        shard_count = 4,
        rounds = 1,
    )
