"""Pinned asynqro build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest", "ltest_prebuilt_suite")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "asynqro_native_library",
        srcs = ["@asynqro//:sources"],
        deps = ["@asynqro//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "asynqro_library",
        srcs = ["@asynqro//:sources"],
        deps = ["@asynqro//:headers"],
        testonly = True,
    )

    ltest_gtest(
        name = "asynqro_tasks",
        srcs = ["@asynqro//:tests/tasks/tasks_test.cpp", "@googletest//:googletest/src/gtest_main.cc"],
        deps = [":asynqro_library", "@googletest//:gtest"],
        discovery_deps = [":asynqro_native_library", "@googletest//:gtest"],
        case_filter = "TasksTest.singleTask:TasksTest.singleDeferredTask:TasksTest.singleDeferredTaskWithCastedFailure:TasksTest.singleVoidTask:TasksTest.singleRunAndForgetTask:TasksTest.singleDeferredTaskWithFailure:TasksTest.singleDeferredTaskFailureWithCastedFailure",
        shard_count = 7,
        rounds = 1,
        strategies = [],
    )

    ltest_prebuilt_suite(
        name = "asynqro_tasks_untimed",
        binary = ":asynqro_tasks_instrumented",
        discovery = ":asynqro_tasks_discovery",
        framework = "gtest",
        case_filter = "TasksTest.singleTask",
        rounds = 1,
    )

    # The early-timeout model can return before the asynchronous result is ready.
    ltest_prebuilt_suite(
        name = "asynqro_timed_wait_probe",
        binary = ":asynqro_tasks_instrumented",
        discovery = ":asynqro_tasks_discovery",
        framework = "gtest",
        case_filter = "TasksTest.single*-TasksTest.singleTask",
        shard_count = 6,
        rounds = 1,
        tags = ["manual"],
    )
