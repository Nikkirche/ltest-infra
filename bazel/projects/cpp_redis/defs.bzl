"""Pinned cpp_redis build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "cpp_redis_reply_native_library",
        srcs = ["@cpp_redis//:sources/core/reply.cpp"],
        deps = ["@cpp_redis//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "cpp_redis_reply_library",
        srcs = ["@cpp_redis//:sources/core/reply.cpp"],
        deps = ["@cpp_redis//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_gtest(
        name = "cpp_redis_reply",
        srcs = ["@cpp_redis//:tests/sources/spec/reply_spec.cpp", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@cpp_redis//:headers", ":cpp_redis_reply_library", "@googletest//:gmock"],
        discovery_deps = ["@cpp_redis//:headers", ":cpp_redis_reply_native_library", "@googletest//:gmock"],
        case_filter = "Reply.*",
        rounds = 1,
        shard_count = 3,
    )
