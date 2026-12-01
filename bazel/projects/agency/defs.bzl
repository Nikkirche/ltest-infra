"""Pinned agency build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "agency_ready_future",
        srcs = ["@agency//:testing/future/always_ready_future.cpp"],
        deps = ["@agency//:headers"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "agency_ready_future_native",
        srcs = ["@agency//:testing/future/always_ready_future.cpp"],
        deps = ["@agency//:headers"],
        testonly = True,
        tags = ["manual"],
    )
