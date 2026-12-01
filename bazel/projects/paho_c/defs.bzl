"""Pinned paho_c build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "paho_base64",
        srcs = ["@paho_c//:src/Base64.c"],
        deps = ["@paho_c//:headers"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "paho_base64_native",
        srcs = ["@paho_c//:src/Base64.c"],
        deps = ["@paho_c//:headers"],
        testonly = True,
        tags = ["manual"],
    )
