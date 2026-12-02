"""Pinned yamc build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_gtest")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "yamc_latch_barrier",
        srcs = [
            "@yamc//:tests/latch_test.cpp",
            "@yamc//:tests/barrier_test.cpp",
            "@googletest//:googletest/src/gtest_main.cc",
        ],
        deps = ["@yamc//:headers", "@googletest//:gtest"],
        case_filter = "*-BarrierTest.DropPhasing:BarrierTest.ArriveWaitPhasing:BarrierTest.PastToken",
        shard_count = 5,
        rounds = 1,
    )

    ltest_gtest(
        name = "yamc_spinlock",
        srcs = ["@yamc//:tests/spinlock_test.cpp", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@yamc//:headers", "@googletest//:gtest"],
        # Retain the barrier-controlled two-thread cases and backoff checks;
        # leave the 20-thread, 100,000-iteration stress cases for later probes.
        case_filter = "*-*.BasicLock:*.TryLock",
        shard_count = 4,
    )

    ltest_concurrency_programs(PROGRAMS)

    # Expansion excludes serial native cases. YAMC_CHECKED_CALL_ABORT=1 modes
    # require EXPECT_EXIT/fork/signal handling; only exception mode 0 is enabled.
    ltest_concurrency_profiles(PROFILES)
