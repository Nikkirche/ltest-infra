"""Pinned urcu build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "urcu_tap",
        srcs = ["@urcu//:tests/utils/tap.c"],
        deps = ["@urcu//:headers"],
        defines = ["_GNU_SOURCE"],
        testonly = True,
    )

    ltest_executable(
        name = "urcu_atomic_api",
        srcs = ["@urcu//:tests/unit/test_uatomic.c"],
        deps = ["@urcu//:headers", ":urcu_tap"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "urcu_atomic_api_native",
        srcs = ["@urcu//:tests/unit/test_uatomic.c"],
        deps = ["@urcu//:headers", ":urcu_tap"],
        testonly = True,
        tags = ["manual"],
    )
