"""Pinned loguru build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "loguru_callbacks",
        srcs = ["@loguru//:test/loguru_test.cpp"],
        deps = ["@loguru//:headers"],
        rounds = 1,
        framework = "executable",
        app_args = ["callback"],
    )

    native.cc_binary(
        name = "loguru_callbacks_native",
        srcs = ["@loguru//:test/loguru_test.cpp"],
        deps = ["@loguru//:headers"],
        testonly = True,
        tags = ["manual"],
    )
