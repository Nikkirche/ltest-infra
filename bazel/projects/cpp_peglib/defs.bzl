"""Pinned cpp_peglib build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "cpp_peglib_threads",
        srcs = ["@cpp_peglib//:test/test_thread.cc", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@cpp_peglib//:headers", "@googletest//:gtest"],
        shard_count = 3,
        rounds = 1,
    )
