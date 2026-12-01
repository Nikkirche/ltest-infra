"""Pinned asyncpp build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_gtest", "ltest_prebuilt_suite")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "asyncpp_mutex",
        srcs = ["@asyncpp//:test/thread_pool.cpp", "@asyncpp//:test/mutex.cpp", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@asyncpp//:headers", "@googletest//:gtest"],
        case_filter = "ASYNCPP.Mutex*",
        shard_count = 2,
        rounds = 20,
    )

    ltest_prebuilt_suite(
        name = "asyncpp_pool_probe",
        binary = ":asyncpp_mutex_instrumented",
        discovery = ":asyncpp_mutex_discovery",
        framework = "gtest",
        case_filter = "ASYNCPP.ThreadPool*",
        shard_count = 2,
        rounds = 20,
        tags = ["manual"],
    )

    ltest_concurrency_profiles(PROFILES)
