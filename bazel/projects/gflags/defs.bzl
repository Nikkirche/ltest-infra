"""Pinned gflags build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_prebuilt_suite")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "gflags_state_helpers_native_library",
        srcs = ["@gflags//:src/gflags.cc", "@gflags//:src/gflags_reporting.cc", "@gflags//:src/gflags_completions.cc"],
        deps = ["@gflags//:headers"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden", "-fvisibility-inlines-hidden"],
        testonly = True,
    )

    ltest_cc_library(
        name = "gflags_state_helpers_library",
        srcs = ["@gflags//:src/gflags.cc", "@gflags//:src/gflags_reporting.cc", "@gflags//:src/gflags_completions.cc"],
        deps = ["@gflags//:headers"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden", "-fvisibility-inlines-hidden"],
        testonly = True,
    )

    native.cc_library(
        name = "gflags_state_helpers_native_objects",
        srcs = ["//projects/gflags:adapters/gflags_helpers.cpp"],
        deps = ["@gflags//:headers", ":gflags_state_helpers_native_library"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden", "-fvisibility-inlines-hidden"],
        alwayslink = True,
        testonly = True,
    )

    ltest_cc_library(
        name = "gflags_state_helpers_objects",
        srcs = ["//projects/gflags:adapters/gflags_helpers.cpp"],
        deps = ["@gflags//:headers", ":gflags_state_helpers_library"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden", "-fvisibility-inlines-hidden"],
        alwayslink = True,
        testonly = True,
    )

    native.cc_binary(
        name = "gflags_state_helpers_native",
        deps = [":gflags_state_helpers_native_objects"],
        testonly = True,
        tags = ["manual"],
    )

    native.cc_binary(
        name = "gflags_state_helpers_instrumented",
        deps = [":gflags_state_helpers_objects", "@ltest_sdk//:runtime"],
        linkopts = ["-pthread", "-Wl,--export-dynamic"],
        testonly = True,
    )

    ltest_prebuilt_suite(
        name = "gflags_state_helpers",
        binary = ":gflags_state_helpers_instrumented",
        discovery = ":gflags_state_helpers_native",
        framework = "executable",
        rounds = 1,
        app_args = [],
    )
