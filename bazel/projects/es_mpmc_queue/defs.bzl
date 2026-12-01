"""Pinned es_mpmc_queue build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_gtest")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "es_mpmc_queue",
        srcs = ["@es_mpmc_queue//:src/gtest_mpmc_queue.cpp"],
        deps = ["@es_mpmc_queue//:headers", "@googletest//:gtest"],
        # Keep the upstream million-transfer and half-million-capacity tests
        # separate from the initial bounded functionality campaign.
        case_filter = "*-*.HashInputOutput:*.hash2:*.hash3:*.different_sizes",
        shard_count = 8,
        rounds = 1,
    )

    ltest_concurrency_profiles(PROFILES)
