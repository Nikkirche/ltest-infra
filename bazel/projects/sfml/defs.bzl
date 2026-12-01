"""Pinned sfml build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_catch2", "ltest_cc_library")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "sfml_angles_native_library",
        srcs = ["@sfml//:test/TestUtilities/SystemUtil.cpp"],
        deps = ["@sfml//:headers", "@catch2//:catch2"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        testonly = True,
    )

    ltest_cc_library(
        name = "sfml_angles_library",
        srcs = ["@sfml//:test/TestUtilities/SystemUtil.cpp"],
        deps = ["@sfml//:headers", "@catch2//:catch2"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        testonly = True,
    )

    ltest_catch2(
        name = "sfml_angles",
        srcs = ["@sfml//:test/System/Angle.test.cpp", "frameworks/catch2_main.cpp"],
        deps = ["@sfml//:headers", "@catch2//:catch2", ":sfml_angles_library"],
        discovery_deps = ["@sfml//:headers", "@catch2//:catch2", ":sfml_angles_native_library"],
        case_filter = "*",
        rounds = 1,
        shard_count = 1,
    )
