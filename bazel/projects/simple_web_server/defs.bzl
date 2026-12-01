"""Pinned simple_web_server build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "simple_web_server_status",
        srcs = ["@simple_web_server//:tests/status_code_test.cpp"],
        deps = ["@simple_web_server//:headers"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "simple_web_server_status_native",
        srcs = ["@simple_web_server//:tests/status_code_test.cpp"],
        deps = ["@simple_web_server//:headers"],
        testonly = True,
        tags = ["manual"],
    )
