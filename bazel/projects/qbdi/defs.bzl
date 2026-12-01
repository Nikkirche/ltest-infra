"""Pinned qbdi build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_catch2", "ltest_cc_library")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "qbdi_ranges_native_library",
        srcs = ["@qbdi//:test/Patch/Utils.cpp"],
        deps = ["@qbdi//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "qbdi_ranges_library",
        srcs = ["@qbdi//:test/Patch/Utils.cpp"],
        deps = ["@qbdi//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_catch2(
        name = "qbdi_ranges",
        srcs = ["@qbdi//:test/API/RangeTest.cpp", "frameworks/catch2_main.cpp"],
        deps = ["@qbdi//:headers", ":qbdi_ranges_library", "@catch2//:catch2"],
        discovery_deps = ["@qbdi//:headers", ":qbdi_ranges_native_library", "@catch2//:catch2"],
        case_filter = "Range-UnitTest",
        rounds = 1,
        shard_count = 1,
    )
