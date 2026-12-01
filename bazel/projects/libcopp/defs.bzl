"""Pinned libcopp build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "libcopp_rc_ptr_native_library",
        srcs = ["@libcopp//:src/libcopp/utils/memory/rc_ptr.cpp"],
        deps = ["@libcopp//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "libcopp_rc_ptr_library",
        srcs = ["@libcopp//:src/libcopp/utils/memory/rc_ptr.cpp"],
        deps = ["@libcopp//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_gtest(
        name = "libcopp_rc_ptr",
        srcs = ["@libcopp//:test/case/rc_ptr_test.cpp", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@libcopp//:headers", ":libcopp_rc_ptr_library", "@googletest//:gmock"],
        discovery_deps = ["@libcopp//:headers", ":libcopp_rc_ptr_native_library", "@googletest//:gmock"],
        case_filter = "rc_ptr.strong_rc_move:rc_ptr.make_strong_rc:rc_ptr.weak_rc_ptr_move:rc_ptr.owner_before:rc_ptr.owner_equal:rc_ptr.owner_hash",
        rounds = 1,
        shard_count = 3,
    )
