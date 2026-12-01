"""Pinned neco build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "neco_error_contract_native_library",
        srcs = ["@neco//:neco.c"],
        deps = ["@neco//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "neco_error_contract_library",
        srcs = ["@neco//:neco.c"],
        deps = ["@neco//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_executable(
        name = "neco_error_contract",
        srcs = ["@neco//:tests/test_errors.c"],
        deps = ["@neco//:headers", ":neco_error_contract_library"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "neco_error_contract_native",
        srcs = ["@neco//:tests/test_errors.c"],
        deps = ["@neco//:headers", ":neco_error_contract_native_library"],
        testonly = True,
        tags = ["manual"],
    )
