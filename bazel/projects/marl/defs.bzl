"""Pinned marl build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest", "ltest_prebuilt_suite")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "marl_native_library",
        srcs = ["@marl//:sources"],
        deps = ["@marl//:headers", "@marl//:fiber_switch"],
        testonly = True,
        tags = ["manual"],
    )

    ltest_cc_library(
        name = "marl_library",
        srcs = ["@marl//:sources"],
        deps = ["@marl//:headers", "@marl//:fiber_switch"],
        testonly = True,
        tags = ["manual"],
    )

    ltest_gtest(
        name = "marl_sync",
        srcs = ["@marl//:src/marl_test.cpp", "@marl//:src/event_test.cpp", "@marl//:src/conditionvariable_test.cpp", "@marl//:src/waitgroup_test.cpp"],
        deps = [":marl_library", "@googletest//:gmock"],
        discovery_deps = [":marl_native_library", "@googletest//:gmock"],
        case_filter = "WithoutBoundScheduler.ConditionVariable:WithoutBoundScheduler.WaitGroupDone:*/0-*EventWaitFor*:*EventWaitUntil*:*EventWaitStressTest*:*ConditionVariableTimeouts*",
        shard_count = 4,
        rounds = 20,
    )

    ltest_prebuilt_suite(
        name = "marl_workers_probe",
        binary = ":marl_sync_instrumented",
        discovery = ":marl_sync_discovery",
        framework = "gtest",
        case_filter = "*/1:*/2-*EventWaitFor*:*EventWaitUntil*:*EventWaitStressTest*:*ConditionVariableTimeouts*",
        shard_count = 7,
        rounds = 20,
        tags = ["manual"],
    )

    # One complete round of the original one-/two-worker cases; longer exploration
    # remains available through marl_workers_probe.
    ltest_prebuilt_suite(
        name = "marl_workers",
        binary = ":marl_sync_instrumented",
        discovery = ":marl_sync_discovery",
        framework = "gtest",
        case_filter = "*/1:*/2-*EventWaitFor*:*EventWaitUntil*:*EventWaitStressTest*:*ConditionVariableTimeouts*",
        shard_count = 7,
        rounds = 1,
    )

    ltest_concurrency_programs(PROGRAMS)

    # Expansion excludes zero-worker scheduler paths and intentional death tests.
    ltest_concurrency_profiles(PROFILES)
