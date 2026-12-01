"""Pinned protobuf build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "protobuf_stringpiece_native_library",
        srcs = ["@protobuf//:src/google/protobuf/stubs/stringpiece.cc", "@protobuf//:src/google/protobuf/stubs/common.cc", "@protobuf//:src/google/protobuf/stubs/status.cc", "@protobuf//:src/google/protobuf/stubs/stringprintf.cc", "@protobuf//:src/google/protobuf/stubs/int128.cc", "@protobuf//:src/google/protobuf/stubs/strutil.cc"],
        deps = ["@protobuf//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "protobuf_stringpiece_library",
        srcs = ["@protobuf//:src/google/protobuf/stubs/stringpiece.cc", "@protobuf//:src/google/protobuf/stubs/common.cc", "@protobuf//:src/google/protobuf/stubs/status.cc", "@protobuf//:src/google/protobuf/stubs/stringprintf.cc", "@protobuf//:src/google/protobuf/stubs/int128.cc", "@protobuf//:src/google/protobuf/stubs/strutil.cc"],
        deps = ["@protobuf//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_gtest(
        name = "protobuf_stringpiece",
        srcs = ["@protobuf//:src/google/protobuf/stubs/stringpiece_unittest.cc", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@protobuf//:headers", ":protobuf_stringpiece_library", "@googletest//:gmock"],
        discovery_deps = ["@protobuf//:headers", ":protobuf_stringpiece_native_library", "@googletest//:gmock"],
        case_filter = "*",
        rounds = 1,
        shard_count = 4,
    )
