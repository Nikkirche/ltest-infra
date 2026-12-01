"""Pinned google_benchmark build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "benchmark_statistics_native_library",
        srcs = ["@google_benchmark//:src/statistics.cc", "@google_benchmark//:src/check.cc", "@google_benchmark//:src/string_util.cc"],
        deps = ["@google_benchmark//:headers"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        testonly = True,
    )

    ltest_cc_library(
        name = "benchmark_statistics_library",
        srcs = ["@google_benchmark//:src/statistics.cc", "@google_benchmark//:src/check.cc", "@google_benchmark//:src/string_util.cc"],
        deps = ["@google_benchmark//:headers"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        testonly = True,
    )

    ltest_gtest(
        name = "benchmark_statistics",
        srcs = ["@google_benchmark//:test/statistics_gtest.cc", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@google_benchmark//:headers", ":benchmark_statistics_library", "@googletest//:gmock"],
        discovery_deps = ["@google_benchmark//:headers", ":benchmark_statistics_native_library", "@googletest//:gmock"],
        case_filter = "*",
        rounds = 1,
        shard_count = 2,
    )
