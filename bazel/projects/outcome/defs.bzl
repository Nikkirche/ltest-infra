"""Pinned outcome build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "outcome_comparison",
        srcs = ["//projects/outcome:adapters/outcome_comparison.cpp", "frameworks/catch2_v2_main.cpp"],
        deps = ["@outcome//:headers", "@quickcpplib//:headers", "@catch2_v2//:headers", ":corral_catch2_runtime"],
        rounds = 1,
        framework = "catch2-v2",
        app_args = ["--reporter=xml", "--use-colour=no", "--order=lex"],
    )

    native.cc_binary(
        name = "outcome_comparison_native",
        srcs = ["//projects/outcome:adapters/outcome_comparison.cpp", "frameworks/catch2_v2_main.cpp"],
        deps = ["@outcome//:headers", "@quickcpplib//:headers", "@catch2_v2//:headers", ":corral_catch2_runtime"],
        testonly = True,
        tags = ["manual"],
    )
