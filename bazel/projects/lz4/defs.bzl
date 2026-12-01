"""Pinned lz4 build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "lz4_blocks_engine",
        srcs = [
            "@lz4//:tests/unit/unittest.c",
            "@lz4//:tests/tools/datagen.c",
            "@lz4//:lib/xxhash.c",
        ],
        deps = ["@lz4//:headers"],
        copts = ["-Dmain=ltest_lz4_main"],
        testonly = True,
    )

    native.cc_library(
        name = "lz4_blocks_native_library",
        srcs = ["@lz4//:lib/lz4.c", "@lz4//:lib/lz4hc.c"],
        deps = ["@lz4//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "lz4_blocks_library",
        srcs = ["@lz4//:lib/lz4.c", "@lz4//:lib/lz4hc.c"],
        deps = ["@lz4//:headers"],
        testonly = True,
    )

    ltest_executable(
        name = "lz4_blocks",
        srcs = ["//projects/lz4:adapters/lz4_main.cpp", "@lz4//:tests/unit/unittest_lz4.c"],
        deps = ["@lz4//:headers", ":lz4_blocks_engine", ":lz4_blocks_library"],
        rounds = 1,
        app_args = [
            "decompress_safe_emptyInput",
            "decompress_safe_oneByteInput",
            "decompress_safe_shortcutEdgeCase",
            "decompress_safe_all0xFF",
            "decompress_safe_ipAtIend",
            "decompress_safe_partial_offset0",
            "compress_default_nullInput",
            "initStream_alignment",
            "createStream",
        ],
    )

    native.cc_binary(
        name = "lz4_blocks_native",
        srcs = ["//projects/lz4:adapters/lz4_main.cpp", "@lz4//:tests/unit/unittest_lz4.c"],
        deps = ["@lz4//:headers", ":lz4_blocks_engine", ":lz4_blocks_native_library"],
        testonly = True,
        tags = ["manual"],
    )
