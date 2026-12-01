"""Pinned cstl build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "cstl_thread_helpers",
        srcs = ["//projects/cstl:adapters/cstl_threads.c"],
        deps = ["@cstl//:headers"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "cstl_thread_helpers_native",
        srcs = ["//projects/cstl:adapters/cstl_threads.c"],
        deps = ["@cstl//:headers"],
        testonly = True,
        tags = ["manual"],
    )
