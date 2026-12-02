"""Pinned readerwriterqueue build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_minitest")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_minitest(
        name = "moodycamel_readerwriterqueue",
        srcs = [
            "@readerwriterqueue//:tests/unittests/unittests.cpp",
            "@readerwriterqueue//:tests/common/simplethread.cpp",
        ],
        deps = ["@readerwriterqueue//:headers"],
        # Keep the two other long stress cases outside the default campaign.
        case_filter = "*,!blocking,!threaded",
        shard_count = 8,
        rounds = 1,
        strategies = [],
    )

    # tests/stabtest/stabtest.cpp runs forever, has no bounded CLI, and only
    # prints errors before returning zero. It needs a bounded completion/output
    # oracle adapter; preserve its original 32-million-element loops.
    ltest_concurrency_profiles(PROFILES)
