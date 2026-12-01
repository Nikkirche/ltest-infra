"""Pinned klib build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "klib_strings_native_library",
        srcs = ["@klib//:kstring.c"],
        deps = ["@klib//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "klib_strings_library",
        srcs = ["@klib//:kstring.c"],
        deps = ["@klib//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_executable(
        name = "klib_strings",
        srcs = ["@klib//:test/kstring_test.c"],
        deps = ["@klib//:headers", ":klib_strings_library"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "klib_strings_native",
        srcs = ["@klib//:test/kstring_test.c"],
        deps = ["@klib//:headers", ":klib_strings_native_library"],
        testonly = True,
        tags = ["manual"],
    )
