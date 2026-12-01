"""Pinned crow build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_catch2")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_catch2(
        name = "crow_utility",
        srcs = ["@crow//:tests/unit_tests/test_utility.cpp", "frameworks/catch2_main.cpp"],
        deps = ["@crow//:headers", "@asio//:headers", "@catch2//:catch2"],
        discovery_deps = ["@crow//:headers", "@asio//:headers", "@catch2//:catch2"],
        case_filter = "*",
        rounds = 1,
        shard_count = 3,
    )
