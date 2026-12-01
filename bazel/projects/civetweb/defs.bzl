"""Pinned civetweb build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_prebuilt_suite")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "civetweb_helpers_native_library",
        srcs = ["@civetweb//:src/civetweb.c"],
        deps = ["@civetweb//:headers", "@check_engine//:engine"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        testonly = True,
    )

    ltest_cc_library(
        name = "civetweb_helpers_library",
        srcs = ["@civetweb//:src/civetweb.c"],
        deps = ["@civetweb//:headers", "@check_engine//:engine"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        testonly = True,
    )

    native.cc_library(
        name = "civetweb_helpers_native_objects",
        srcs = ["//projects/civetweb:adapters/civetweb_helpers.c"],
        deps = ["@civetweb//:headers", "@check_engine//:engine", ":civetweb_helpers_native_library"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        alwayslink = True,
        testonly = True,
    )

    ltest_cc_library(
        name = "civetweb_helpers_objects",
        srcs = ["//projects/civetweb:adapters/civetweb_helpers.c"],
        deps = ["@civetweb//:headers", "@check_engine//:engine", ":civetweb_helpers_library"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        alwayslink = True,
        testonly = True,
    )

    native.cc_binary(
        name = "civetweb_helpers_native",
        deps = [":civetweb_helpers_native_objects"],
        testonly = True,
        tags = ["manual"],
    )

    native.cc_binary(
        name = "civetweb_helpers_instrumented",
        deps = [":civetweb_helpers_objects", "@ltest_sdk//:runtime"],
        linkopts = ["-pthread", "-Wl,--export-dynamic"],
        testonly = True,
    )

    ltest_prebuilt_suite(
        name = "civetweb_helpers",
        binary = ":civetweb_helpers_instrumented",
        discovery = ":civetweb_helpers_native",
        framework = "executable",
        rounds = 1,
        app_args = [],
    )
