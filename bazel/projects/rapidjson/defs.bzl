"""Pinned rapidjson build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "rapidjson_allocators",
        srcs = [
            "@rapidjson//:test/unittest/allocatorstest.cpp",
            "@rapidjson//:test/unittest/unittest.cpp",
        ],
        deps = ["@rapidjson//:headers", "@googletest//:gtest"],
        shard_count = 4,
        rounds = 1,
    )
