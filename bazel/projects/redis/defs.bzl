"""Pinned redis build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "redis_crc64_native_library",
        srcs = ["@redis//:src/crc64.c", "@redis//:src/crcspeed.c", "@redis//:src/crccombine.c", "@redis//:src/zmalloc.c", "@redis//:src/redisassert.c"],
        deps = ["@redis//:headers"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        testonly = True,
    )

    ltest_cc_library(
        name = "redis_crc64_library",
        srcs = ["@redis//:src/crc64.c", "@redis//:src/crcspeed.c", "@redis//:src/crccombine.c", "@redis//:src/zmalloc.c", "@redis//:src/redisassert.c"],
        deps = ["@redis//:headers"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        testonly = True,
    )

    # Internal C groups exit before server workers start. Keep CRC64 serial
    # and manual; server/driver coverage requires a separate integration.
    ltest_executable(
        name = "redis_crc64",
        srcs = ["//projects/redis:adapters/redis_crc64.c"],
        deps = ["@redis//:headers", ":redis_crc64_library"],
        rounds = 1,
        framework = "executable",
        app_args = [],
        tags = ["manual", "serial"],
    )

    native.cc_binary(
        name = "redis_crc64_native",
        srcs = ["//projects/redis:adapters/redis_crc64.c"],
        deps = ["@redis//:headers", ":redis_crc64_native_library"],
        testonly = True,
        tags = ["manual"],
    )
