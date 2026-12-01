"""Pinned boost_multiprecision build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "boost_multiprecision_optional",
        srcs = ["@boost_multiprecision//:test/test_optional_compat.cpp"],
        deps = ["@boost_multiprecision//:headers"],
        rounds = 1,
    )

    native.cc_binary(
        name = "boost_multiprecision_optional_native",
        srcs = ["@boost_multiprecision//:test/test_optional_compat.cpp"],
        deps = ["@boost_multiprecision//:headers"],
        testonly = True,
        tags = ["manual"],
    )
