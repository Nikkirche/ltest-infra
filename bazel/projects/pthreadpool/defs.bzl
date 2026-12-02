"""Pinned pthreadpool build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "pthreadpool_native_library",
        srcs = ["@pthreadpool//:sources"],
        deps = ["@pthreadpool//:headers"],
        copts = ["-std=gnu11"],
        testonly = True,
    )

    ltest_cc_library(
        name = "pthreadpool_library",
        srcs = ["@pthreadpool//:sources"],
        deps = ["@pthreadpool//:headers"],
        copts = ["-std=gnu11"],
        testonly = True,
    )

    ltest_gtest(
        name = "pthreadpool_c",
        srcs = ["@pthreadpool//:test/pthreadpool.cc", "@googletest//:googletest/src/gtest_main.cc"],
        deps = [":pthreadpool_library", "@googletest//:gtest"],
        discovery_deps = [":pthreadpool_native_library", "@googletest//:gtest"],
        case_filter = "CreateAndDestroy.*:Parallelize1D.*",
        shard_count = 15,
        rounds = 1,
    )

    ltest_concurrency_programs(PROGRAMS)

    # Expansion omits serial dispatch paths; original C++ dispatch tests use
    # no worker pool and remain excluded.
    ltest_concurrency_profiles(PROFILES)
