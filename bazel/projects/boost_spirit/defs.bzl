"""Pinned boost_spirit build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "boost_spirit_predicate",
        srcs = ["@boost_spirit//:test/qi/and_predicate.cpp"],
        deps = ["@boost_spirit//:headers"],
        rounds = 1,
    )

    native.cc_binary(
        name = "boost_spirit_predicate_native",
        srcs = ["@boost_spirit//:test/qi/and_predicate.cpp"],
        deps = ["@boost_spirit//:headers"],
        testonly = True,
        tags = ["manual"],
    )
