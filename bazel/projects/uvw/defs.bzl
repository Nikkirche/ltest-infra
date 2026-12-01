"""Pinned uvw build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_gtest")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "uvw_emitter",
        srcs = ["@uvw//:test/uvw/emitter.cpp", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@uvw//:headers", "@libuv//:headers", ":libuv_library", "@googletest//:gmock"],
        discovery_deps = ["@uvw//:headers", "@libuv//:headers", ":libuv_native_library", "@googletest//:gmock"],
        case_filter = "*",
        rounds = 1,
        shard_count = 2,
    )

    ltest_concurrency_programs(PROGRAMS)

    ltest_concurrency_profiles(PROFILES)
