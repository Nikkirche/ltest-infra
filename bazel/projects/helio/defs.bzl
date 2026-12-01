"""Pinned helio build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "helio_string_sso",
        srcs = ["@helio//:base/string_view_sso_test.cc", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@helio//:headers", "@abseil//:headers", "@google_benchmark//:headers", "@google_benchmark//:native_runtime", "@googletest//:gmock"],
        discovery_deps = ["@helio//:headers", "@abseil//:headers", "@google_benchmark//:headers", "@google_benchmark//:native_runtime", "@googletest//:gmock"],
        case_filter = "*",
        rounds = 1,
        shard_count = 1,
    )
