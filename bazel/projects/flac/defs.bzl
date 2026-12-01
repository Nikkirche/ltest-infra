"""Pinned flac build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "flac_format_native_library",
        srcs = ["@flac//:src/libFLAC/format.c"],
        deps = ["@flac//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "flac_format_library",
        srcs = ["@flac//:src/libFLAC/format.c"],
        deps = ["@flac//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_executable(
        name = "flac_format",
        srcs = ["@flac//:src/test_libFLAC/format.c", "//projects/flac:adapters/flac_format.c"],
        deps = ["@flac//:headers", ":flac_format_library"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "flac_format_native",
        srcs = ["@flac//:src/test_libFLAC/format.c", "//projects/flac:adapters/flac_format.c"],
        deps = ["@flac//:headers", ":flac_format_native_library"],
        testonly = True,
        tags = ["manual"],
    )
