"""Pinned transwarp build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_catch2", "ltest_prebuilt_suite")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""

    # Its vendored Catch2 3.3.2 header matches @catch2 byte for byte.
    ltest_catch2(
        name = "transwarp_tasks",
        srcs = [
            "frameworks/catch2_main.cpp",
            "@transwarp//:test/test.cpp",
            "@transwarp//:test/test_executors.cpp",
            "@transwarp//:test/test_schedule.cpp",
        ],
        deps = ["@transwarp//:headers", "@catch2//:catch2"],
        case_filter = "~schedule_with_three_tasks_consume_any",
        shard_count = 12,
        rounds = 1,
    )

    ltest_prebuilt_suite(
        name = "transwarp_consume_any_probe",
        binary = ":transwarp_tasks_instrumented",
        discovery = ":transwarp_tasks_discovery",
        framework = "catch2",
        case_filter = "schedule_with_three_tasks_consume_any",
        strategies = [],
        rounds = 1,
        tags = ["manual"],
    )

    ltest_concurrency_programs(PROGRAMS)

    # Expansion excludes cases whose native dispatch runs sequentially.
    ltest_concurrency_profiles(PROFILES)
