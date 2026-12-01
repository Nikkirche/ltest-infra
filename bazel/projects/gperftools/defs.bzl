"""Pinned gperftools build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "gperftools_function_ref",
        srcs = ["@gperftools//:src/tests/function_ref_test.cc", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@gperftools//:headers", "@googletest//:gmock"],
        discovery_deps = ["@gperftools//:headers", "@googletest//:gmock"],
        case_filter = "*",
        rounds = 1,
        shard_count = 2,
    )
