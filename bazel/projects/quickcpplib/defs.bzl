"""Pinned quickcpplib build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "quickcpp_spinlock_api",
        srcs = ["//projects/quickcpplib:adapters/quickcpp_spinlocks.cpp", "frameworks/catch2_v2_main.cpp"],
        deps = ["@quickcpplib//:headers", "@catch2_v2//:headers", ":corral_catch2_runtime"],
        rounds = 1,
        framework = "catch2-v2",
        app_args = ["works / spinlock / binary,works / spinlock / shared", "--reporter=xml", "--use-colour=no", "--order=lex"],
    )

    native.cc_binary(
        name = "quickcpp_spinlock_api_native",
        srcs = ["//projects/quickcpplib:adapters/quickcpp_spinlocks.cpp", "frameworks/catch2_v2_main.cpp"],
        deps = ["@quickcpplib//:headers", "@catch2_v2//:headers", ":corral_catch2_runtime"],
        testonly = True,
        tags = ["manual"],
    )
