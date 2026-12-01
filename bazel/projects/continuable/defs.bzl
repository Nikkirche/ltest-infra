"""Pinned continuable build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "continuable_functional",
        srcs = [
            "@continuable//:test/unit-test/test-continuable.cpp",
            "@continuable//:test/unit-test/single/test-continuable-promise.cpp",
            "@continuable//:test/unit-test/single/test-continuable-result.cpp",
            "@continuable//:test/unit-test/single/test-continuable-ready.cpp",
            "@continuable//:test/unit-test/multi/test-continuable-base-executors.cpp",
            "@googletest//:googletest/src/gtest_main.cc",
        ],
        deps = ["@continuable//:headers", "@googletest//:gtest"],
        shard_count = 12,
        rounds = 20,
    )
