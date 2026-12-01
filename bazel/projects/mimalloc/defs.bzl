"""Pinned mimalloc build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_cc_library(
        name = "mimalloc_library",
        srcs = ["@mimalloc//:src/static.c"],
        deps = ["@mimalloc//:headers"],
        testonly = True,
    )

    ltest_executable(
        name = "mimalloc_api",
        srcs = ["@mimalloc//:test/test-api.c"],
        deps = [":mimalloc_library"],
        rounds = 1,
        tags = ["manual"],
    )

    # The QSBR regression includes static.c with its upstream CPython hooks.
    ltest_executable(
        name = "mimalloc_qsbr",
        srcs = ["@mimalloc//:test/test-qsbr.c"],
        deps = ["@mimalloc//:headers"],
        rounds = 1,
    )

    native.cc_binary(
        name = "mimalloc_qsbr_native",
        srcs = ["@mimalloc//:test/test-qsbr.c"],
        deps = ["@mimalloc//:headers"],
        testonly = True,
        tags = ["manual"],
    )
