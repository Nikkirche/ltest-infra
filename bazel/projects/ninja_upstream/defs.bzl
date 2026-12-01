"""Pinned ninja_upstream build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "ninja_edit_distance_native_library",
        srcs = ["@ninja_upstream//:src/edit_distance.cc"],
        deps = ["@ninja_upstream//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "ninja_edit_distance_library",
        srcs = ["@ninja_upstream//:src/edit_distance.cc"],
        deps = ["@ninja_upstream//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_gtest(
        name = "ninja_edit_distance",
        srcs = ["@ninja_upstream//:src/edit_distance_test.cc", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@ninja_upstream//:headers", ":ninja_edit_distance_library", "@googletest//:gmock"],
        discovery_deps = ["@ninja_upstream//:headers", ":ninja_edit_distance_native_library", "@googletest//:gmock"],
        case_filter = "*",
        rounds = 1,
        shard_count = 2,
    )
