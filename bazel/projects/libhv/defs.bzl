"""Pinned libhv build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "libhv_base64_native_library",
        srcs = ["@libhv//:util/base64.c"],
        deps = ["@libhv//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "libhv_base64_library",
        srcs = ["@libhv//:util/base64.c"],
        deps = ["@libhv//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_executable(
        name = "libhv_base64",
        srcs = ["//projects/libhv:adapters/libhv_base64.c"],
        deps = ["@libhv//:headers", ":libhv_base64_library"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "libhv_base64_native",
        srcs = ["//projects/libhv:adapters/libhv_base64.c"],
        deps = ["@libhv//:headers", ":libhv_base64_native_library"],
        testonly = True,
        tags = ["manual"],
    )
