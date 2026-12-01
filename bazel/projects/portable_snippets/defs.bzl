"""Pinned portable_snippets build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "portable_atomic_api",
        srcs = ["@portable_snippets//:tests/atomic.c"],
        deps = ["@portable_snippets//:headers", "@munit//:munit"],
        rounds = 1,
        framework = "executable",
        app_args = ["--no-fork"],
    )

    native.cc_binary(
        name = "portable_atomic_api_native",
        srcs = ["@portable_snippets//:tests/atomic.c"],
        deps = ["@portable_snippets//:headers", "@munit//:munit"],
        testonly = True,
        tags = ["manual"],
    )
