"""Pinned spdlog build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_catch2")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_catch2(
        name = "spdlog_async",
        srcs = ["frameworks/catch2_main.cpp", "@spdlog//:tests/test_async.cpp", "@spdlog//:tests/utils.cpp"],
        deps = ["@spdlog//:headers", "@catch2//:catch2"],
        case_filter = "basic async test*,flush,multi threads,async zero queue size,bad_tp",
        shard_count = 5,
        rounds = 1,
    )

    ltest_catch2(
        name = "spdlog_mpmc_queue",
        srcs = ["frameworks/catch2_main.cpp", "@spdlog//:tests/test_mpmc_q.cpp"],
        deps = ["@spdlog//:headers", "@catch2//:catch2"],
        case_filter = "*",
        shard_count = 8,
        rounds = 1,
    )

    native.cc_binary(
        name = "spdlog_mpmc_queue_native",
        srcs = ["frameworks/catch2_main.cpp", "@spdlog//:tests/test_mpmc_q.cpp"],
        deps = ["@spdlog//:headers", "@catch2//:catch2"],
        testonly = True,
        tags = ["manual"],
    )

    ltest_concurrency_programs(PROGRAMS)

    ltest_concurrency_profiles(PROFILES)
