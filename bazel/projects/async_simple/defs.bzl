"""Pinned async_simple build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_gtest", "ltest_prebuilt_suite")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "async_simple_thread_pool",
        srcs = ["@async_simple//:async_simple/test/dotest.cpp", "@async_simple//:async_simple/util/test/ThreadPoolTest.cpp"],
        deps = ["@async_simple//:headers", "@googletest//:gmock"],
        shard_count = 2,
        rounds = 20,
    )

    ltest_gtest(
        name = "async_simple_coro_sync",
        srcs = [
            "@async_simple//:async_simple/test/dotest.cpp",
            "@async_simple//:async_simple/coro/test/LatchTest.cpp",
            "@async_simple//:async_simple/coro/test/SpinLockTest.cpp",
        ],
        deps = ["@async_simple//:coroutine_headers", "@googletest//:gmock"],
        case_filter = "*-SpinLockTest.testLockImmediately",
        shard_count = 4,
        rounds = 20,
    )

    ltest_prebuilt_suite(
        name = "async_simple_spin_lock_immediate",
        binary = ":async_simple_coro_sync_instrumented",
        discovery = ":async_simple_coro_sync_discovery",
        framework = "gtest",
        case_filter = "SpinLockTest.testLockImmediately",
        rounds = 20,
        strategies = [],
    )

    ltest_prebuilt_suite(
        name = "async_simple_spin_lock_immediate_probe",
        binary = ":async_simple_coro_sync_instrumented",
        discovery = ":async_simple_coro_sync_discovery",
        framework = "gtest",
        case_filter = "SpinLockTest.testLockImmediately",
        rounds = 20,
        tags = ["manual"],
    )

    ltest_concurrency_programs(PROGRAMS)

    ltest_concurrency_profiles(PROFILES)
