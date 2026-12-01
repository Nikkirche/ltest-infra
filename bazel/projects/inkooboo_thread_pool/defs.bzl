"""Pinned inkooboo_thread_pool build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    [
        ltest_gtest(
            name = "inkooboo_" + suite,
            srcs = ["@inkooboo_thread_pool//:tests/" + suite + ".t.cpp"],
            deps = ["@inkooboo_thread_pool//:headers", "@googletest//:gtest"],
            shard_count = shards,
            rounds = 20,
        )
        for suite, shards in [("thread_pool", 1), ("thread_pool_options", 1), ("fixed_function", 4)]
    ]
