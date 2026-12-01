"""Pinned binlog build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_doctest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "binlog_doctest_runtime",
        srcs = ["@binlog//:test/unit/UnitTest.cpp"],
        deps = ["@binlog//:headers"],
        copts = ["-Dmain=ltest_doctest_main"],
        testonly = True,
    )

    ltest_doctest(
        name = "binlog_session",
        srcs = [
            "frameworks/doctest_main.cpp",
            "@binlog//:test/unit/binlog/TestQueue.cpp",
            "@binlog//:test/unit/binlog/TestSession.cpp",
            "@binlog//:test/unit/binlog/TestSessionWriter.cpp",
            "@binlog//:test/unit/binlog/test_utils.cpp",
        ],
        deps = [":binlog_library", ":binlog_doctest_runtime"],
        discovery_deps = [":binlog_native_library", ":binlog_doctest_runtime"],
        case_filter = "*,!transmit_more,!swap_writers_of_different_sessions",
        shard_count = 6,
        rounds = 1,
    )

    native.cc_library(
        name = "binlog_native_library",
        srcs = ["@binlog//:sources"],
        deps = ["@binlog//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "binlog_library",
        srcs = ["@binlog//:sources"],
        deps = ["@binlog//:headers"],
        testonly = True,
    )
