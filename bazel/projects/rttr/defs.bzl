"""Pinned rttr build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "rttr_enum_flags",
        srcs = ["@rttr//:src/unit_tests/misc/enum_flags_test.cpp", "frameworks/catch2_v2_main.cpp"],
        deps = ["@rttr//:headers", "@catch2_v2//:headers", ":corral_catch2_runtime"],
        rounds = 1,
        framework = "catch2-v2",
        app_args = ["--reporter=xml", "--use-colour=no", "--order=lex"],
    )

    native.cc_binary(
        name = "rttr_enum_flags_native",
        srcs = ["@rttr//:src/unit_tests/misc/enum_flags_test.cpp", "frameworks/catch2_v2_main.cpp"],
        deps = ["@rttr//:headers", "@catch2_v2//:headers", ":corral_catch2_runtime"],
        testonly = True,
        tags = ["manual"],
    )
