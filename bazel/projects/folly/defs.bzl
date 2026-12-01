"""Pinned folly build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_gtest")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "folly_atomic_lists",
        srcs = [
            "@folly//:folly/test/AtomicLinkedListTest.cpp",
            "@googletest//:googletest/src/gtest_main.cc",
        ],
        deps = ["@folly//:headers", "@googletest//:gtest"],
        case_filter = "*-AtomicIntrusiveLinkedList.Stress",
        shard_count = 4,
        rounds = 1,
    )

    ltest_concurrency_profiles(PROFILES)
