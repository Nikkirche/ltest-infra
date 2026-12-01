"""Pinned caches build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    # Additional upstream suites; retain original bodies and workload sizes.

    ltest_gtest(
        name = "caches_policies",
        srcs = [
            "@caches//:test/lru_cache_tests.cpp",
            "@caches//:test/lfu_cache_tests.cpp",
            "@caches//:test/fifo_cache_tests.cpp",
            "@caches//:test/nopolicy_cache_tests.cpp",
            "@googletest//:googletest/src/gtest_main.cc",
        ],
        deps = ["@caches//:headers", "@googletest//:gtest"],
        shard_count = 9,
        rounds = 1,
    )
