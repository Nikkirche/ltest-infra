"""Pinned mbrossard_threadpool build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_cc_library(
        name = "mbrossard_threadpool_library",
        srcs = ["@mbrossard_threadpool//:src/threadpool.c"],
        deps = ["@mbrossard_threadpool//:headers"],
        testonly = True,
        tags = ["manual"],
    )

    [
        ltest_executable(
            name = "mbrossard_threadpool_" + suite,
            srcs = ["@mbrossard_threadpool//:tests/" + suite + ".c"],
            deps = [":mbrossard_threadpool_library"],
            rounds = 1,
            tags = ["manual"],
        )
        for suite in ["shutdown", "thrdtest"]
    ]

    native.cc_library(
        name = "mbrossard_threadpool_native_library",
        srcs = ["@mbrossard_threadpool//:src/threadpool.c"],
        deps = ["@mbrossard_threadpool//:headers"],
        testonly = True,
        tags = ["manual"],
    )

    [
        native.cc_binary(
            name = "mbrossard_threadpool_" + suite + "_native",
            srcs = ["@mbrossard_threadpool//:tests/" + suite + ".c"],
            deps = [":mbrossard_threadpool_native_library"],
            testonly = True,
            tags = ["manual"],
        )
        for suite in ["shutdown", "thrdtest"]
    ]
