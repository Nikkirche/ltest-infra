"""Pinned tidwall_btree build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "tidwall_btree_all_native_library",
        srcs = ["@tidwall_btree//:btree.c"],
        deps = ["@tidwall_btree//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "tidwall_btree_all_library",
        srcs = ["@tidwall_btree//:btree.c"],
        deps = ["@tidwall_btree//:headers"],
        testonly = True,
    )

    ltest_executable(
        name = "tidwall_btree_all",
        srcs = ["@tidwall_btree//:tests/test_btree.c"],
        deps = ["@tidwall_btree//:headers", ":tidwall_btree_all_library"],
        rounds = 1,
        app_args = ["searcher"],
    )

    native.cc_binary(
        name = "tidwall_btree_all_native",
        srcs = ["@tidwall_btree//:tests/test_btree.c"],
        deps = ["@tidwall_btree//:headers", ":tidwall_btree_all_native_library"],
        testonly = True,
        tags = ["manual"],
    )
