"""Pinned libcds build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "libcds_native_library",
        srcs = ["@libcds//:sources"],
        deps = ["@libcds//:headers"],
        copts = ["-mcx16"],
        local_defines = ["CDS_BUILD_STATIC_LIB"],
        testonly = True,
    )

    ltest_cc_library(
        name = "libcds_library",
        srcs = ["@libcds//:sources"],
        deps = ["@libcds//:headers"],
        copts = ["-mcx16"],
        local_defines = ["CDS_BUILD_STATIC_LIB"],
        testonly = True,
    )

    native.cc_library(
        name = "libcds_native_test_objects",
        srcs = ["@libcds//:queue_test_sources"],
        deps = [":libcds_native_library", "@googletest//:gtest"],
        copts = ["-mcx16"],
        alwayslink = True,
        testonly = True,
    )

    ltest_cc_library(
        name = "libcds_test_objects",
        srcs = ["@libcds//:queue_test_sources"],
        deps = [":libcds_library", "@googletest//:gtest"],
        copts = ["-mcx16"],
        alwayslink = True,
        testonly = True,
    )

    ltest_gtest(
        name = "libcds_queues",
        srcs = [],
        deps = [":libcds_test_objects"],
        discovery_deps = [":libcds_native_test_objects"],
        shard_count = 8,
        rounds = 1,
    )

    native.cc_library(
        name = "libcds_stack_native_test_objects",
        srcs = ["@libcds//:stack_test_sources"],
        deps = [":libcds_native_library", ":boost_thread_native_library", "@googletest//:gtest"],
        copts = ["-mcx16"],
        alwayslink = True,
        testonly = True,
    )

    ltest_cc_library(
        name = "libcds_stack_test_objects",
        srcs = ["@libcds//:stack_test_sources"],
        deps = [":libcds_library", ":boost_thread_library", "@googletest//:gtest"],
        copts = ["-mcx16"],
        alwayslink = True,
        testonly = True,
    )

    ltest_gtest(
        name = "libcds_stacks",
        srcs = [],
        deps = [":libcds_stack_test_objects"],
        discovery_deps = [":libcds_stack_native_test_objects"],
        shard_count = 34,
        rounds = 1,
    )

    native.cc_library(
        name = "libcds_remaining_queue_native_test_objects",
        srcs = ["@libcds//:remaining_queue_test_sources"],
        deps = [":libcds_native_library", ":boost_thread_native_library", "@googletest//:gtest"],
        copts = ["-mcx16"],
        alwayslink = True,
        testonly = True,
    )

    ltest_cc_library(
        name = "libcds_remaining_queue_test_objects",
        srcs = ["@libcds//:remaining_queue_test_sources"],
        deps = [":libcds_library", ":boost_thread_library", "@googletest//:gtest"],
        copts = ["-mcx16"],
        alwayslink = True,
        testonly = True,
    )

    ltest_gtest(
        name = "libcds_remaining_queues",
        srcs = [],
        deps = [":libcds_remaining_queue_test_objects"],
        discovery_deps = [":libcds_remaining_queue_native_test_objects"],
        shard_count = 50,
        rounds = 1,
    )

    native.cc_library(
        name = "libcds_deque_pqueue_native_test_objects",
        srcs = ["@libcds//:deque_and_pqueue_test_sources"],
        deps = [":libcds_native_library", ":boost_thread_native_library", "@googletest//:gtest"],
        copts = ["-mcx16"],
        alwayslink = True,
        testonly = True,
    )

    ltest_cc_library(
        name = "libcds_deque_pqueue_test_objects",
        srcs = ["@libcds//:deque_and_pqueue_test_sources"],
        deps = [":libcds_library", ":boost_thread_library", "@googletest//:gtest"],
        copts = ["-mcx16"],
        alwayslink = True,
        testonly = True,
    )

    ltest_gtest(
        name = "libcds_deque_pqueue",
        srcs = [],
        deps = [":libcds_deque_pqueue_test_objects"],
        discovery_deps = [":libcds_deque_pqueue_native_test_objects"],
        shard_count = 20,
        rounds = 1,
    )

    [
        native.cc_library(
            name = "libcds_" + family + "_list_native_test_objects",
            srcs = ["@libcds//:" + family + "_list_test_sources"],
            deps = [":libcds_native_library", ":boost_thread_native_library", "@googletest//:gtest"],
            copts = ["-mcx16"],
            alwayslink = True,
            testonly = True,
        )
        for family in ["iterable", "lazy", "michael"]
    ]

    [
        ltest_cc_library(
            name = "libcds_" + family + "_list_test_objects",
            srcs = ["@libcds//:" + family + "_list_test_sources"],
            deps = [":libcds_library", ":boost_thread_library", "@googletest//:gtest"],
            copts = ["-mcx16"],
            alwayslink = True,
            testonly = True,
        )
        for family in ["iterable", "lazy", "michael"]
    ]

    [
        ltest_gtest(
            name = "libcds_" + family + "_list",
            srcs = [],
            deps = [":libcds_" + family + "_list_test_objects"],
            discovery_deps = [":libcds_" + family + "_list_native_test_objects"],
            shard_count = shards,
            rounds = 1,
        )
        for family, shards in [("iterable", 10), ("lazy", 35), ("michael", 35)]
    ]
