"""Pinned libuv build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "libuv_native_library",
        srcs = ["@libuv//:sources"],
        deps = ["@libuv//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "libuv_library",
        srcs = ["@libuv//:sources"],
        deps = ["@libuv//:headers"],
        testonly = True,
    )

    ltest_gtest(
        name = "libuv_threads",
        srcs = ["@libuv//:thread_tests", "@libuv//:gtest_adapter", "@googletest//:googletest/src/gtest_main.cc"],
        deps = [":libuv_library", "@googletest//:gtest"],
        discovery_deps = [":libuv_native_library", "@googletest//:gtest"],
        case_filter = "Libuv.thread_create:Libuv.thread_equal:Libuv.thread_local_storage:Libuv.thread_mutex:Libuv.thread_mutex_recursive:Libuv.thread_rwlock:Libuv.thread_rwlock_trylock:Libuv.barrier_*:Libuv.condvar_1:Libuv.condvar_2:Libuv.semaphore_2:Libuv.semaphore_3",
        shard_count = 8,
        rounds = 20,
    )

    ltest_concurrency_profiles(PROFILES)
