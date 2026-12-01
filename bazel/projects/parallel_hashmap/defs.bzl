"""Pinned parallel_hashmap build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_gtest", "ltest_prebuilt_suite")

def project_targets():
    """Register this project without changing upstream workloads."""
    [
        ltest_gtest(
            name = "phmap_" + suite,
            srcs = ["@parallel_hashmap//:tests/" + source + ".cc", "@googletest//:googletest/src/gtest_main.cc"],
            deps = ["@parallel_hashmap//:headers", "@googletest//:gmock"],
            case_filter = "ParallelFlatHashMap.*-*.IteratesMsan",
            shard_count = 8,
            rounds = 1,
        )
        for suite, source in [
            ("shared_mutex", "parallel_flat_hash_map_test"),
            ("mutex", "parallel_flat_hash_map_mutex_test"),
        ]
    ]

    [
        ltest_prebuilt_suite(
            name = "phmap_" + suite + "_iteration",
            binary = ":phmap_" + suite + "_instrumented",
            discovery = ":phmap_" + suite + "_discovery",
            framework = "gtest",
            case_filter = "ParallelFlatHashMap.IteratesMsan",
            strategies = [],
            rounds = 1,
        )
        for suite in ["shared_mutex", "mutex"]
    ]
