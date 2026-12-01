"""Pinned tinycthread build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_executable")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "tinycthread_functional",
        srcs = ["@tinycthread//:source/tinycthread.c", "@tinycthread//:test/test.c"],
        deps = ["@tinycthread//:headers"],
        app_args = ["-s", "1729", "thread-arg-and-retval", "thread-local-storage", "condition-variables", "yield", "thread-specific-storage"],
        rounds = 20,
    )

    native.cc_binary(
        name = "concurrency_tinycthread_native",
        srcs = ["@tinycthread//:source/tinycthread.c", "@tinycthread//:test/test.c"],
        deps = ["@tinycthread//:headers"],
        testonly = True,
    )

    ltest_concurrency_profiles(PROFILES)
