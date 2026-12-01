"""Pinned hiredis build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_prebuilt_suite")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "hiredis_protocol_native_library",
        srcs = ["@hiredis//:hiredis.c", "@hiredis//:read.c", "@hiredis//:sds.c", "@hiredis//:alloc.c", "@hiredis//:net.c", "@hiredis//:sockcompat.c"],
        deps = ["@hiredis//:headers"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        testonly = True,
    )

    ltest_cc_library(
        name = "hiredis_protocol_library",
        srcs = ["@hiredis//:hiredis.c", "@hiredis//:read.c", "@hiredis//:sds.c", "@hiredis//:alloc.c", "@hiredis//:net.c", "@hiredis//:sockcompat.c"],
        deps = ["@hiredis//:headers"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        testonly = True,
    )

    native.cc_library(
        name = "hiredis_protocol_native_objects",
        srcs = ["//projects/hiredis:adapters/hiredis_helpers.c"],
        deps = ["@hiredis//:headers", ":hiredis_protocol_native_library"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        alwayslink = True,
        testonly = True,
    )

    ltest_cc_library(
        name = "hiredis_protocol_objects",
        srcs = ["//projects/hiredis:adapters/hiredis_helpers.c"],
        deps = ["@hiredis//:headers", ":hiredis_protocol_library"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        alwayslink = True,
        testonly = True,
    )

    native.cc_binary(
        name = "hiredis_protocol_native",
        deps = [":hiredis_protocol_native_objects"],
        testonly = True,
        tags = ["manual"],
    )

    native.cc_binary(
        name = "hiredis_protocol_instrumented",
        deps = [":hiredis_protocol_objects", "@ltest_sdk//:runtime"],
        linkopts = ["-pthread", "-Wl,--export-dynamic"],
        testonly = True,
    )

    ltest_prebuilt_suite(
        name = "hiredis_protocol",
        binary = ":hiredis_protocol_instrumented",
        discovery = ":hiredis_protocol_native",
        framework = "executable",
        rounds = 1,
        app_args = [],
    )
