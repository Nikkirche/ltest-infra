"""Pinned snmalloc build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "snmalloc_bits",
        srcs = ["@snmalloc//:src/test/func/bits/bits.cc"],
        deps = ["@snmalloc//:headers"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "snmalloc_bits_native",
        srcs = ["@snmalloc//:src/test/func/bits/bits.cc"],
        deps = ["@snmalloc//:headers"],
        testonly = True,
        tags = ["manual"],
    )
