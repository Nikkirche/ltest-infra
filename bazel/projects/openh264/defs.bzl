"""Pinned openh264 build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "openh264_list_native_library",
        srcs = ["@openh264//:codec/common/src/WelsTaskThread.cpp", "@openh264//:codec/common/src/WelsThread.cpp", "@openh264//:codec/common/src/WelsThreadLib.cpp"],
        deps = ["@openh264//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "openh264_list_library",
        srcs = ["@openh264//:codec/common/src/WelsTaskThread.cpp", "@openh264//:codec/common/src/WelsThread.cpp", "@openh264//:codec/common/src/WelsThreadLib.cpp"],
        deps = ["@openh264//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_gtest(
        name = "openh264_list",
        srcs = ["@openh264//:test/common/CWelsListTest.cpp", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@openh264//:headers", ":openh264_list_library", "@googletest//:gmock"],
        discovery_deps = ["@openh264//:headers", ":openh264_list_native_library", "@googletest//:gmock"],
        case_filter = "CWelsList.*",
        rounds = 1,
        shard_count = 3,
    )
