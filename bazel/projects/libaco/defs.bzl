"""Pinned libaco build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "libaco_coroutine_tutorial_native_library",
        srcs = ["@libaco//:aco.c", "@libaco//:acosw.S"],
        deps = ["@libaco//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "libaco_coroutine_tutorial_library",
        srcs = ["@libaco//:aco.c", "@libaco//:acosw.S"],
        deps = ["@libaco//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_executable(
        name = "libaco_coroutine_tutorial",
        srcs = ["@libaco//:test_aco_tutorial_0.c"],
        deps = ["@libaco//:headers", ":libaco_coroutine_tutorial_library"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "libaco_coroutine_tutorial_native",
        srcs = ["@libaco//:test_aco_tutorial_0.c"],
        deps = ["@libaco//:headers", ":libaco_coroutine_tutorial_native_library"],
        testonly = True,
        tags = ["manual"],
    )
