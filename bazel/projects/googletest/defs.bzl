"""Pinned googletest build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_gtest")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "googletest_threading",
        srcs = [
            "@googletest//:googletest/test/googletest-port-test.cc",
            "@googletest//:googletest/src/gtest_main.cc",
        ],
        deps = ["@googletest//:gtest"],
        case_filter = "ThreadLocalTest.*:ThreadWithParamTest.*:MutexTest.*",
        shard_count = 4,
        rounds = 1,
    )

    ltest_concurrency_profiles(PROFILES)
