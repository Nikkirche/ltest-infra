"""Pinned libunifex build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "libunifex_native_library",
        srcs = ["@libunifex//:sources"],
        deps = ["@libunifex//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "libunifex_library",
        srcs = ["@libunifex//:sources"],
        deps = ["@libunifex//:headers"],
        testonly = True,
    )

    ltest_gtest(
        name = "libunifex_manual_reset_event",
        srcs = ["@libunifex//:test/async_manual_reset_event_v2_test.cpp", "@googletest//:googletest/src/gtest_main.cc"],
        deps = [":libunifex_library", "@googletest//:gmock"],
        discovery_deps = [":libunifex_native_library", "@googletest//:gmock"],
        shard_count = 8,
        rounds = 20,
    )

    [
        ltest_gtest(
            name = "libunifex_" + suite,
            srcs = ["@libunifex//:test/async_" + suite + "_test.cpp", "@libunifex//:test/get_return_address_mock.cpp", "@googletest//:googletest/src/gtest_main.cc"],
            deps = [":libunifex_library", "@libunifex//:test_config", "@googletest//:gmock"],
            discovery_deps = [":libunifex_native_library", "@libunifex//:test_config", "@googletest//:gmock"],
            shard_count = shards,
            rounds = 20,
        )
        for suite, shards in [("manual_reset_event_v1", 6), ("auto_reset_event", 3)]
    ]

    [
        ltest_gtest(
            name = "libunifex_" + suite,
            srcs = ["@libunifex//:test/" + suite + "_test.cpp", "@libunifex//:test/get_return_address_mock.cpp", "@googletest//:googletest/src/gtest_main.cc"],
            deps = [":libunifex_library", "@libunifex//:test_config", "@googletest//:gmock"],
            discovery_deps = [":libunifex_native_library", "@libunifex//:test_config", "@googletest//:gmock"],
            case_filter = "*-async_scope_test.lots_of_threads_works",
            shard_count = shards,
            rounds = 20,
        )
        for suite, shards in [("async_scope", 10), ("async_scope_v0", 3)]
    ]

    ltest_gtest(
        name = "libunifex_mutex_and_stop",
        srcs = ["@libunifex//:test/async_mutex_v2_test.cpp", "@libunifex//:test/fused_stop_source_test.cpp", "@libunifex//:test/get_return_address_mock.cpp", "@googletest//:googletest/src/gtest_main.cc"],
        deps = [":libunifex_library", "@libunifex//:test_config", "@googletest//:gmock"],
        discovery_deps = [":libunifex_native_library", "@libunifex//:test_config", "@googletest//:gmock"],
        case_filter = "async_mutex_v2.*:async_mutex_v2_test.dekker_pattern:async_mutex_v2_test.try_lock_then_async_lock_waiter:FusedStopSource.*-async_mutex_v2.multiple_threads",
        shard_count = 7,
        rounds = 20,
    )

    ltest_concurrency_programs(PROGRAMS)

    # Inline cancellation callbacks create no native workers and stay excluded.
    ltest_concurrency_profiles(PROFILES)
