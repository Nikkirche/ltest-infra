"""Pinned libcoro build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_catch2", "ltest_cc_library")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "libcoro_native_library",
        srcs = ["@libcoro//:sources"],
        deps = ["@libcoro//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "libcoro_library",
        srcs = ["@libcoro//:sources"],
        deps = ["@libcoro//:headers"],
        testonly = True,
    )

    ltest_catch2(
        name = "libcoro_sync_and_pool",
        srcs = ["//projects/libcoro:adapters/libcoro_main.cpp", "@libcoro//:test/main.cpp", "@libcoro//:test/test_mutex.cpp", "@libcoro//:test/test_latch.cpp", "@libcoro//:test/test_thread_pool.cpp"],
        deps = [":libcoro_library", "@libcoro//:catch2"],
        discovery_deps = [":libcoro_native_library", "@libcoro//:catch2"],
        case_filter = "mutex *,latch *,thread_pool one worker*,thread_pool 1 worker task spawns another task",
        shard_count = 5,
        rounds = 20,
    )

    ltest_catch2(
        name = "libcoro_more_sync",
        srcs = ["//projects/libcoro:adapters/libcoro_main.cpp", "@libcoro//:test/main.cpp", "@libcoro//:test/test_event.cpp", "@libcoro//:test/test_shared_mutex.cpp", "@libcoro//:test/test_queue.cpp", "@libcoro//:test/test_semaphore.cpp", "@libcoro//:test/test_ring_buffer.cpp"],
        deps = [":libcoro_library", "@libcoro//:catch2"],
        discovery_deps = [":libcoro_native_library", "@libcoro//:catch2"],
        case_filter = "event *,mutex *,queue *,queue.try_pop,semaphore binary*,semaphore release*,semaphore try_acquire,semaphore produce consume,semaphore max(),ring_buffer single*,ring_buffer is*,ring_buffer issue*,ring_buffer shutdown*,ring_buffer notify*,ring_buffer max_size",
        shard_count = 13,
        rounds = 20,
    )

    # Expansion excludes serial and inline-coroutine cases with no native workers.
    ltest_concurrency_profiles(PROFILES)
