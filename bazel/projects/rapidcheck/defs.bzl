"""Pinned rapidcheck build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "rapidcheck_apply_tuple",
        srcs = ["frameworks/catch2_v2_main.cpp", "@rapidcheck//:test/detail/ApplyTupleTests.cpp"],
        deps = ["@rapidcheck//:headers", "@catch2_v2//:headers", ":corral_catch2_runtime"],
        rounds = 1,
        framework = "catch2-v2",
        app_args = ["--reporter=xml", "--use-colour=no", "--order=lex"],
    )

    native.cc_binary(
        name = "rapidcheck_apply_tuple_native",
        srcs = ["frameworks/catch2_v2_main.cpp", "@rapidcheck//:test/detail/ApplyTupleTests.cpp"],
        deps = ["@rapidcheck//:headers", "@catch2_v2//:headers", ":corral_catch2_runtime"],
        testonly = True,
        tags = ["manual"],
    )
