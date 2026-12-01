"""Pinned range_v3 build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "range_v3_variant",
        srcs = ["@range_v3//:test/utility/variant.cpp"],
        deps = ["@range_v3//:headers"],
        rounds = 1,
    )

    native.cc_binary(
        name = "range_v3_variant_native",
        srcs = ["@range_v3//:test/utility/variant.cpp"],
        deps = ["@range_v3//:headers"],
        testonly = True,
        tags = ["manual"],
    )
