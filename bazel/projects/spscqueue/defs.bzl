"""Pinned spscqueue build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_executable", "ltest_prebuilt_suite")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "rigtorp_spscqueue",
        srcs = ["@spscqueue//:src/SPSCQueueTest.cpp"],
        deps = ["@spscqueue//:headers"],
        # The unchanged stress loop transfers 100,000 elements per round.
        # PCT also exceeded the longer single-round retry budget.
        rounds = 1,
        strategies = [],
    )

    ltest_prebuilt_suite(
        name = "rigtorp_spscqueue_pct_probe",
        binary = ":rigtorp_spscqueue_instrumented",
        discovery = ":rigtorp_spscqueue_instrumented",
        framework = "executable",
        rounds = 1,
        tags = ["manual"],
    )

    native.cc_binary(
        name = "concurrency_rigtorp_spscqueue_native",
        srcs = ["@spscqueue//:src/SPSCQueueTest.cpp"],
        deps = ["@spscqueue//:headers"],
        testonly = True,
    )

    ltest_concurrency_profiles(PROFILES)
