"""Pinned highway build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "highway_native_library",
        srcs = ["@highway//:sources"],
        deps = ["@highway//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "highway_library",
        srcs = ["@highway//:sources"],
        deps = ["@highway//:headers"],
        testonly = True,
    )

    ltest_gtest(
        name = "highway_thread_pool",
        srcs = ["@highway//:hwy/contrib/thread_pool/thread_pool_test.cc", "@googletest//:googletest/src/gtest_main.cc"],
        deps = [":highway_library", "@googletest//:gtest"],
        discovery_deps = [":highway_native_library", "@googletest//:gtest"],
        case_filter = "ThreadPoolTest.TestSmallAssignments:ThreadPoolTest.TestCounter:ThreadPoolTest.TestWaiter",
        shard_count = 3,
        rounds = 1,
    )

    ltest_concurrency_profiles(PROFILES)
