"""Pinned dp_thread_pool build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_doctest")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_doctest(
        name = "dp_thread_safe_queue",
        srcs = [
            "@dp_thread_pool//:test/source/main.cpp",
            "@dp_thread_pool//:test/source/thread_safe_queue.cpp",
        ],
        deps = ["@dp_thread_pool//:headers", "@doctest//:doctest"],
        shard_count = 2,
        rounds = 20,
    )

    ltest_doctest(
        name = "dp_thread_pool",
        srcs = [
            "@dp_thread_pool//:test/source/main.cpp",
            "@dp_thread_pool//:test/source/thread_pool.cpp",
        ],
        deps = ["@dp_thread_pool//:headers", "@doctest//:doctest"],
        case_filter = "Constructing a pool with zero threads throws,Ensure input params are properly passed,Recursive enqueue calls work correctly",
        shard_count = 3,
        rounds = 1,
    )

    ltest_concurrency_profiles(PROFILES)
