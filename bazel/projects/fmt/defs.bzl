"""Pinned fmt build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "fmt_native_library",
        srcs = ["@fmt//:sources"],
        deps = ["@fmt//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "fmt_library",
        srcs = ["@fmt//:sources"],
        deps = ["@fmt//:headers"],
        testonly = True,
    )

    ltest_gtest(
        name = "fmt_locking_formatter",
        srcs = ["@fmt//:test/format-test.cc", "@fmt//:test/test-main.cc", "@fmt//:test/gtest-extra.cc", "@fmt//:test/util.cc"],
        deps = [":fmt_library", "@googletest//:gmock"],
        discovery_deps = [":fmt_native_library", "@googletest//:gmock"],
        case_filter = "format_test.locking_formatter",
        rounds = 20,
    )

    ltest_concurrency_programs(PROGRAMS)

    ltest_concurrency_profiles(PROFILES)
