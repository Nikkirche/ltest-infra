"""Pinned lfbb build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_catch2", "ltest_cc_library")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "lfbb_buffer_api_native_library",
        srcs = ["@lfbb//:lfbb/src/lfbb.c"],
        deps = ["@lfbb//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "lfbb_buffer_api_library",
        srcs = ["@lfbb//:lfbb/src/lfbb.c"],
        deps = ["@lfbb//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_catch2(
        name = "lfbb_buffer_api",
        srcs = ["@lfbb//:tests/tests.cpp", "frameworks/catch2_main.cpp"],
        deps = ["@lfbb//:headers", ":lfbb_buffer_api_library", "@catch2//:catch2"],
        discovery_deps = ["@lfbb//:headers", ":lfbb_buffer_api_native_library", "@catch2//:catch2"],
        case_filter = "*",
        rounds = 1,
        shard_count = 3,
    )
