"""Pinned rxcpp build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_prebuilt_suite")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_binary(
        name = "rxcpp_all_operator_native",
        srcs = ["@rxcpp//:Rx/v2/test/operators/all.cpp", "frameworks/catch2_v2_main.cpp"],
        deps = ["@rxcpp//:headers", "@catch2_v2//:headers", ":corral_catch2_runtime"],
        copts = ["-fdelayed-template-parsing"],
        testonly = True,
        tags = ["manual"],
    )

    ltest_cc_library(
        name = "rxcpp_all_operator_objects",
        srcs = ["@rxcpp//:Rx/v2/test/operators/all.cpp", "frameworks/catch2_v2_main.cpp"],
        deps = ["@rxcpp//:headers", "@catch2_v2//:headers", ":corral_catch2_runtime"],
        copts = ["-fdelayed-template-parsing"],
        testonly = True,
        alwayslink = True,
    )

    native.cc_binary(
        name = "rxcpp_all_operator_instrumented",
        deps = [":rxcpp_all_operator_objects", "@ltest_sdk//:runtime"],
        linkopts = ["-pthread", "-Wl,--export-dynamic"],
        testonly = True,
    )

    ltest_prebuilt_suite(
        name = "rxcpp_all_operator",
        binary = ":rxcpp_all_operator_instrumented",
        discovery = ":rxcpp_all_operator_native",
        framework = "catch2-v2",
        app_args = ["--reporter=xml", "--use-colour=no", "--order=lex"],
        rounds = 1,
    )
