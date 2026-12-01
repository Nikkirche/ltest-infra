"""Pinned mongoose build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_prebuilt_suite")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "mongoose_helpers_native_library",
        srcs = ["@mongoose//:mongoose.c"],
        deps = ["@mongoose//:headers"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        testonly = True,
    )

    ltest_cc_library(
        name = "mongoose_helpers_library",
        srcs = ["@mongoose//:mongoose.c"],
        deps = ["@mongoose//:headers"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        testonly = True,
    )

    native.cc_library(
        name = "mongoose_helpers_native_objects",
        srcs = ["//projects/mongoose:adapters/mongoose_helpers.c"],
        deps = ["@mongoose//:headers", ":mongoose_helpers_native_library"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        alwayslink = True,
        testonly = True,
    )

    ltest_cc_library(
        name = "mongoose_helpers_objects",
        srcs = ["//projects/mongoose:adapters/mongoose_helpers.c"],
        deps = ["@mongoose//:headers", ":mongoose_helpers_library"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        alwayslink = True,
        testonly = True,
    )

    native.cc_binary(
        name = "mongoose_helpers_native",
        deps = [":mongoose_helpers_native_objects"],
        testonly = True,
        tags = ["manual"],
    )

    native.cc_binary(
        name = "mongoose_helpers_instrumented",
        deps = [":mongoose_helpers_objects", "@ltest_sdk//:runtime"],
        linkopts = ["-pthread", "-Wl,--export-dynamic"],
        testonly = True,
    )

    ltest_prebuilt_suite(
        name = "mongoose_helpers",
        binary = ":mongoose_helpers_instrumented",
        discovery = ":mongoose_helpers_native",
        framework = "executable",
        rounds = 1,
        app_args = [],
    )
