"""Pinned stb build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "stb_sprintf",
        srcs = ["//projects/stb:adapters/stb_sprintf_impl.c", "@stb//:tests/test_sprintf.c"],
        deps = ["@stb//:headers"],
        rounds = 1,
    )

    native.cc_binary(
        name = "stb_sprintf_native",
        srcs = ["//projects/stb:adapters/stb_sprintf_impl.c", "@stb//:tests/test_sprintf.c"],
        deps = ["@stb//:headers"],
        testonly = True,
        tags = ["manual"],
    )
