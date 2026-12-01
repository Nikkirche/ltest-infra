"""Pinned libdill build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "libdill_scheduler_tree",
        srcs = ["@libdill//:tests/rbtree.c"],
        deps = ["@libdill//:headers"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "libdill_scheduler_tree_native",
        srcs = ["@libdill//:tests/rbtree.c"],
        deps = ["@libdill//:headers"],
        testonly = True,
        tags = ["manual"],
    )
