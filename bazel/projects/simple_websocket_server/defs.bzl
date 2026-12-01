"""Pinned simple_websocket_server build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "simple_websocket_crypto",
        srcs = ["@simple_websocket_server//:tests/crypto_test.cpp"],
        deps = ["@simple_websocket_server//:headers"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "simple_websocket_crypto_native",
        srcs = ["@simple_websocket_server//:tests/crypto_test.cpp"],
        deps = ["@simple_websocket_server//:headers"],
        testonly = True,
        tags = ["manual"],
    )
