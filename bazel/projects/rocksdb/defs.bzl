"""Pinned rocksdb build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "rocksdb_coding_native_library",
        srcs = ["@rocksdb//:util/coding.cc", "@rocksdb//:port/stack_trace.cc", "@rocksdb//:util/slice.cc", "@rocksdb//:util/string_util.cc"],
        deps = ["@rocksdb//:headers", "@googletest//:gtest"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden", "-fvisibility-inlines-hidden"],
        testonly = True,
    )

    ltest_cc_library(
        name = "rocksdb_coding_library",
        srcs = ["@rocksdb//:util/coding.cc", "@rocksdb//:port/stack_trace.cc", "@rocksdb//:util/slice.cc", "@rocksdb//:util/string_util.cc"],
        deps = ["@rocksdb//:headers", "@googletest//:gtest"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden", "-fvisibility-inlines-hidden"],
        testonly = True,
    )

    ltest_executable(
        name = "rocksdb_coding",
        srcs = ["@rocksdb//:util/coding_test.cc"],
        deps = ["@rocksdb//:headers", "@googletest//:gtest", ":rocksdb_coding_library"],
        rounds = 1,
        framework = "executable",
        app_args = ["--gtest_filter=Coding.EncodingOutput:Coding.Varint32Overflow:Coding.Varint32Truncation:Coding.Varint64Overflow:Coding.Varint64Truncation:Coding.Strings", "--gtest_color=no"],
    )

    native.cc_binary(
        name = "rocksdb_coding_native",
        srcs = ["@rocksdb//:util/coding_test.cc"],
        deps = ["@rocksdb//:headers", "@googletest//:gtest", ":rocksdb_coding_native_library"],
        testonly = True,
        tags = ["manual"],
    )
