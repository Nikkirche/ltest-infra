"""Pinned rpmalloc build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_prebuilt_suite")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "rpmalloc_overflow_native_library",
        srcs = ["@rpmalloc//:rpmalloc/rpmalloc.c", "@rpmalloc//:test/thread.c"],
        deps = ["@rpmalloc//:headers"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        testonly = True,
    )

    ltest_cc_library(
        name = "rpmalloc_overflow_library",
        srcs = ["@rpmalloc//:rpmalloc/rpmalloc.c", "@rpmalloc//:test/thread.c"],
        deps = ["@rpmalloc//:headers"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        testonly = True,
    )

    native.cc_library(
        name = "rpmalloc_overflow_native_objects",
        srcs = ["//projects/rpmalloc:adapters/rpmalloc_overflow.c"],
        deps = ["@rpmalloc//:headers", ":rpmalloc_overflow_native_library"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        alwayslink = True,
        testonly = True,
    )

    ltest_cc_library(
        name = "rpmalloc_overflow_objects",
        srcs = ["//projects/rpmalloc:adapters/rpmalloc_overflow.c"],
        deps = ["@rpmalloc//:headers", ":rpmalloc_overflow_library"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        alwayslink = True,
        testonly = True,
    )

    native.cc_binary(
        name = "rpmalloc_overflow_native",
        deps = [":rpmalloc_overflow_native_objects"],
        testonly = True,
        tags = ["manual"],
    )

    native.cc_binary(
        name = "rpmalloc_overflow_instrumented",
        deps = [":rpmalloc_overflow_objects", "@ltest_sdk//:runtime"],
        linkopts = ["-pthread", "-Wl,--export-dynamic"],
        testonly = True,
    )

    ltest_prebuilt_suite(
        name = "rpmalloc_overflow",
        binary = ":rpmalloc_overflow_instrumented",
        discovery = ":rpmalloc_overflow_native",
        framework = "executable",
        rounds = 1,
        app_args = [],
    )
