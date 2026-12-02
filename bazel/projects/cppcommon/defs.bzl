"""Pinned cppcommon build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_catch2", "ltest_cc_library")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_catch2(
        name = "cppcommon_atomic_queues",
        srcs = ["@cppcommon//:tests/test_threads_spsc_ring_queue.cpp", "@cppcommon//:tests/test_threads_mpmc_ring_queue.cpp", "@cppcommon//:tests/test_threads_mpsc_linked_queue.cpp", "frameworks/catch2_main.cpp"],
        deps = ["@cppcommon//:headers", "@catch2//:catch2"],
        discovery_deps = ["@cppcommon//:headers", "@catch2//:catch2"],
        case_filter = "*",
        rounds = 1,
        shard_count = 3,
    )

    native.cc_library(
        name = "concurrency_cppcommon_native_library",
        srcs = ["@cppcommon//:concurrency_sources"],
        deps = ["@cppcommon//:headers", ":fmt_native_library"],
        linkopts = ["-pthread", "-ldl", "-lrt"],
        testonly = True,
    )

    ltest_cc_library(
        name = "concurrency_cppcommon_library",
        srcs = ["@cppcommon//:concurrency_sources"],
        deps = ["@cppcommon//:headers", ":fmt_library"],
        linkopts = ["-pthread", "-ldl", "-lrt"],
        testonly = True,
    )

    ltest_concurrency_programs(PROGRAMS)

    # Expansion excludes scalar/uncontended cases with no native workers.
    # Named IPC primitives need per-attempt namespace isolation.
    ltest_concurrency_profiles(PROFILES)
