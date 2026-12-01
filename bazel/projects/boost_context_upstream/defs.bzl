"""Pinned boost_context_upstream build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "boost_context_apply",
        srcs = ["@boost_context_upstream//:test/test_apply.cpp"],
        deps = ["@boost_context_upstream//:headers"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "boost_context_apply_native",
        srcs = ["@boost_context_upstream//:test/test_apply.cpp"],
        deps = ["@boost_context_upstream//:headers"],
        testonly = True,
        tags = ["manual"],
    )
