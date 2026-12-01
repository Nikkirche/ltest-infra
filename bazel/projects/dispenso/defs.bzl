"""Pinned dispenso build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "dispenso_native_library",
        srcs = ["@dispenso//:sources"],
        deps = ["@dispenso//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "dispenso_library",
        srcs = ["@dispenso//:sources"],
        deps = ["@dispenso//:headers"],
        testonly = True,
    )

    ltest_gtest(
        name = "dispenso_sync",
        srcs = [
            "@dispenso//:tests/latch_test.cpp",
            "@dispenso//:tests/completion_event_test.cpp",
            "@dispenso//:tests/rw_lock_test.cpp",
            "@googletest//:googletest/src/gtest_main.cc",
        ],
        deps = [":dispenso_library", "@googletest//:gtest"],
        discovery_deps = [":dispenso_native_library", "@googletest//:gtest"],
        case_filter = "Latch.*:CompletionEvent.*:RWLock.SimpleUncontested:RWLock.TryLockFailsWithActiveReader:RWLock.TestAlignment",
        shard_count = 8,
        rounds = 20,
    )

    ltest_concurrency_profiles(PROFILES)
