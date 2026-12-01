"""Pinned cppfs build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "cppfs_paths_native_library",
        srcs = ["@cppfs//:source/cppfs/source/FilePath.cpp"],
        deps = ["@cppfs//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "cppfs_paths_library",
        srcs = ["@cppfs//:source/cppfs/source/FilePath.cpp"],
        deps = ["@cppfs//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_gtest(
        name = "cppfs_paths",
        srcs = ["@cppfs//:source/tests/cppfs-test/FilePath_test.cpp", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@cppfs//:headers", ":cppfs_paths_library", "@googletest//:gmock"],
        discovery_deps = ["@cppfs//:headers", ":cppfs_paths_native_library", "@googletest//:gmock"],
        case_filter = "*",
        rounds = 1,
        shard_count = 1,
    )
