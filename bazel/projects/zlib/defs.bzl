"""Pinned zlib build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "zlib_example_native_library",
        srcs = [
            "@zlib//:adler32.c",
            "@zlib//:compress.c",
            "@zlib//:crc32.c",
            "@zlib//:deflate.c",
            "@zlib//:gzclose.c",
            "@zlib//:gzlib.c",
            "@zlib//:gzread.c",
            "@zlib//:gzwrite.c",
            "@zlib//:infback.c",
            "@zlib//:inffast.c",
            "@zlib//:inflate.c",
            "@zlib//:inftrees.c",
            "@zlib//:trees.c",
            "@zlib//:uncompr.c",
            "@zlib//:zutil.c",
        ],
        deps = ["@zlib//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "zlib_example_library",
        srcs = [
            "@zlib//:adler32.c",
            "@zlib//:compress.c",
            "@zlib//:crc32.c",
            "@zlib//:deflate.c",
            "@zlib//:gzclose.c",
            "@zlib//:gzlib.c",
            "@zlib//:gzread.c",
            "@zlib//:gzwrite.c",
            "@zlib//:infback.c",
            "@zlib//:inffast.c",
            "@zlib//:inflate.c",
            "@zlib//:inftrees.c",
            "@zlib//:trees.c",
            "@zlib//:uncompr.c",
            "@zlib//:zutil.c",
        ],
        deps = ["@zlib//:headers"],
        testonly = True,
    )

    ltest_executable(
        name = "zlib_example",
        srcs = ["@zlib//:test/example.c"],
        deps = ["@zlib//:headers", ":zlib_example_library"],
        rounds = 1,
    )

    native.cc_binary(
        name = "zlib_example_native",
        srcs = ["@zlib//:test/example.c"],
        deps = ["@zlib//:headers", ":zlib_example_native_library"],
        testonly = True,
        tags = ["manual"],
    )
