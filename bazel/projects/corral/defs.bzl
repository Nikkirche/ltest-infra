"""Pinned corral build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "corral_catch2_runtime",
        srcs = ["frameworks/catch2_v2_runtime.cpp"],
        deps = ["@catch2_v2//:headers"],
        testonly = True,
    )

    ltest_executable(
        name = "corral_synchronization",
        framework = "catch2-v2",
        srcs = ["frameworks/catch2_v2_main.cpp", "@corral//:test/sync_primitive_test.cc", "@corral//:test/channel_test.cc"],
        deps = ["@corral//:headers", ":corral_catch2_runtime"],
        app_args = ["--reporter=xml", "--use-colour=no", "--order=lex"],
        rounds = 1,
    )

    native.cc_binary(
        name = "corral_synchronization_native",
        srcs = ["frameworks/catch2_v2_main.cpp", "@corral//:test/sync_primitive_test.cc", "@corral//:test/channel_test.cc"],
        deps = ["@corral//:headers", ":corral_catch2_runtime"],
        testonly = True,
        tags = ["manual"],
    )
