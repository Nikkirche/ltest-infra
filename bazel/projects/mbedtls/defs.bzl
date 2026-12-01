"""Pinned mbedtls build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "mbedtls_base64_native_library",
        srcs = ["@mbedtls//:library/base64.c"],
        deps = ["@mbedtls//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "mbedtls_base64_library",
        srcs = ["@mbedtls//:library/base64.c"],
        deps = ["@mbedtls//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_executable(
        name = "mbedtls_base64",
        srcs = ["//projects/mbedtls:adapters/mbedtls_base64.c"],
        deps = ["@mbedtls//:headers", ":mbedtls_base64_library"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "mbedtls_base64_native",
        srcs = ["//projects/mbedtls:adapters/mbedtls_base64.c"],
        deps = ["@mbedtls//:headers", ":mbedtls_base64_native_library"],
        testonly = True,
        tags = ["manual"],
    )
