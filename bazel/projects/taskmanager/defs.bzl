"""Pinned taskmanager build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "taskmanager_priority_queue",
        srcs = ["@taskmanager//:test/detail/PriorityQueueTest.cpp", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@taskmanager//:headers", "@googletest//:gmock"],
        discovery_deps = ["@taskmanager//:headers", "@googletest//:gmock"],
        case_filter = "*",
        rounds = 1,
        shard_count = 2,
    )

    native.cc_library(
        name = "concurrency_taskmanager_native_library",
        srcs = ["@taskmanager//:concurrency_sources"],
        deps = ["@taskmanager//:headers"],
        linkopts = ["-pthread"],
        testonly = True,
    )

    ltest_cc_library(
        name = "concurrency_taskmanager_library",
        srcs = ["@taskmanager//:concurrency_sources"],
        deps = ["@taskmanager//:headers"],
        linkopts = ["-pthread"],
        testonly = True,
    )

    ltest_concurrency_programs(PROGRAMS)

    ltest_concurrency_profiles(PROFILES)
