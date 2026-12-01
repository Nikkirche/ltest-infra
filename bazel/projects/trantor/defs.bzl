"""Pinned trantor build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "trantor_buffer_native",
        srcs = ["@trantor//:trantor/utils/MsgBuffer.cc"],
        deps = ["@trantor//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "trantor_buffer_library",
        srcs = ["@trantor//:trantor/utils/MsgBuffer.cc"],
        deps = ["@trantor//:headers"],
        testonly = True,
    )

    ltest_gtest(
        name = "trantor_buffer",
        srcs = ["@trantor//:trantor/unittests/MsgBufferUnittest.cc"],
        deps = [":trantor_buffer_library", "@googletest//:gtest"],
        discovery_deps = [":trantor_buffer_native", "@googletest//:gtest"],
        shard_count = 3,
        rounds = 1,
    )
