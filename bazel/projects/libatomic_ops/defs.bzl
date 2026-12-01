"""Pinned libatomic_ops build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "libatomic_ops_api",
        srcs = ["//projects/libatomic_ops:adapters/libatomic_ops_api.c"],
        deps = ["@libatomic_ops//:headers"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "libatomic_ops_api_native",
        srcs = ["//projects/libatomic_ops:adapters/libatomic_ops_api.c"],
        deps = ["@libatomic_ops//:headers"],
        testonly = True,
        tags = ["manual"],
    )
