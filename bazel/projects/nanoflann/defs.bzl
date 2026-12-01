"""Pinned nanoflann build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_gtest")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "nanoflann_node_layout",
        srcs = ["@nanoflann//:tests/test_kdtree_nodes.cpp", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@nanoflann//:headers", "@googletest//:gmock"],
        discovery_deps = ["@nanoflann//:headers", "@googletest//:gmock"],
        case_filter = "kdtree_nodes.node_is_compact_and_trivially_copyable:kdtree_nodes.node_array_honors_node_alignment:kdtree_nodes.empty_index_has_no_nodes",
        rounds = 1,
        shard_count = 3,
    )

    ltest_concurrency_programs(PROGRAMS)

    ltest_concurrency_profiles(PROFILES)
