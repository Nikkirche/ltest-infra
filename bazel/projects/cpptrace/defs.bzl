"""Pinned cpptrace build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "cpptrace_failure_reporter",
        srcs = ["@cpptrace//:src/utils/error.cpp"],
        deps = ["@cpptrace//:headers"],
        copts = ["-fvisibility=hidden", "-ffunction-sections", "-fdata-sections"],
        linkopts = ["-Wl,--gc-sections"],
        testonly = True,
    )

    native.cc_library(
        name = "cpptrace_views_native_library",
        copts = ["-ffunction-sections", "-fdata-sections"],
        srcs = ["@cpptrace//:src/utils/string_view.cpp"],
        deps = ["@cpptrace//:headers", ":cpptrace_failure_reporter"],
        testonly = True,
    )

    ltest_cc_library(
        name = "cpptrace_views_library",
        copts = ["-ffunction-sections", "-fdata-sections"],
        srcs = ["@cpptrace//:src/utils/string_view.cpp"],
        deps = ["@cpptrace//:headers", ":cpptrace_failure_reporter"],
        testonly = True,
    )

    ltest_gtest(
        name = "cpptrace_views",
        srcs = [
            "@cpptrace//:test/unit/internals/string_view.cpp",
            "@cpptrace//:test/unit/internals/span.cpp",
            "@googletest//:googletest/src/gtest_main.cc",
        ],
        deps = [
            "@cpptrace//:headers",
            ":cpptrace_failure_reporter",
            ":cpptrace_views_library",
            "@googletest//:gmock",
        ],
        discovery_deps = [
            "@cpptrace//:headers",
            ":cpptrace_failure_reporter",
            ":cpptrace_views_native_library",
            "@googletest//:gmock",
        ],
        case_filter = "*",
        shard_count = 2,
        rounds = 1,
    )
