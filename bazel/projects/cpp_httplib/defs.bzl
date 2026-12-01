"""Pinned cpp_httplib build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_gtest", "ltest_prebuilt_suite")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""

    # Five-repository expansion: upstream workloads and assertions are unchanged.
    ltest_gtest(
        name = "cpp_httplib_thread_pool",
        srcs = ["@cpp_httplib//:test/test_thread_pool.cc", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@cpp_httplib//:headers", "@googletest//:gtest"],
        case_filter = "ThreadPoolTest.BasicTaskExecution:ThreadPoolTest.FixedPoolWhenMaxEqualsBase:ThreadPoolTest.InvalidMaxThreadsThrows:ThreadPoolTest.EnqueueAfterShutdownReturnsFalse:ThreadPoolTest.ConcurrentEnqueue",
        shard_count = 5,
        rounds = 20,
    )

    # Upstream fault injection also prevents LTest from creating its TLS donors.
    ltest_prebuilt_suite(
        name = "cpp_httplib_thread_creation_probe",
        binary = ":cpp_httplib_thread_pool_instrumented",
        discovery = ":cpp_httplib_thread_pool_discovery",
        framework = "gtest",
        case_filter = "ThreadPoolTest.ConstructorRecoversWhenThreadCreationFails",
        strategies = [],
        rounds = 1,
        tags = ["manual"],
    )

    ltest_concurrency_profiles(PROFILES)
