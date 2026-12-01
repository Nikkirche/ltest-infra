"""Pinned sigslot build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_executable", "ltest_gtest")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "sigslot_emission",
        srcs = ["@sigslot//:thread_adapter", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@sigslot//:headers", "@googletest//:gtest"],
        case_filter = "SigslotThreaded.test_threaded_emission",
        rounds = 1,
        timeout = "long",
    )

    ltest_executable(
        name = "sigslot_recursive",
        srcs = ["@sigslot//:test/recursive.cpp"],
        deps = ["@sigslot//:headers"],
        rounds = 20,
    )

    native.cc_binary(
        name = "sigslot_recursive_native",
        srcs = ["@sigslot//:test/recursive.cpp"],
        deps = ["@sigslot//:headers"],
        testonly = True,
        tags = ["manual"],
    )

    ltest_concurrency_profiles(PROFILES)
