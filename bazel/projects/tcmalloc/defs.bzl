"""Pinned tcmalloc build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "tcmalloc_prefetch",
        srcs = ["@tcmalloc//:tcmalloc/internal/prefetch_test.cc", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@tcmalloc//:headers", "@abseil//:headers", "@googletest//:gmock"],
        discovery_deps = ["@tcmalloc//:headers", "@abseil//:headers", "@googletest//:gmock"],
        case_filter = "*",
        rounds = 1,
        shard_count = 3,
    )
