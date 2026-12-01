"""Pinned yaclib build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "yaclib_native_library",
        srcs = ["@yaclib//:sources"],
        deps = ["@yaclib//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "yaclib_library",
        srcs = ["@yaclib//:sources"],
        deps = ["@yaclib//:headers"],
        testonly = True,
    )

    ltest_gtest(
        name = "yaclib_executors",
        srcs = [
            "@yaclib//:test/test.cpp",
            "@yaclib//:test/unit/runtime/fair_thread_pool.cpp",
            "@yaclib//:test/unit/exe/strand.cpp",
        ],
        deps = [":yaclib_library", "@googletest//:gtest"],
        discovery_deps = [":yaclib_native_library", "@googletest//:gtest"],
        case_filter = "FairThreadPool.JustWork:FairThreadPool.ExecuteFrom:FairThreadPool.SingleThreadFIFO:Manual.Alive:InlineCall.Alive:InlineDrop.Alive:ExecuteTask.Simple:StrandOverStrand.Simple:Stack.Simple",
        shard_count = 9,
        rounds = 20,
    )

    ltest_concurrency_profiles(PROFILES)
