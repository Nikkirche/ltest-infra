"""Pinned xenium build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_gtest", "ltest_prebuilt_suite")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "xenium_vyukov_queue",
        srcs = [
            "@xenium//:test/main.cpp",
            "@xenium//:test/vyukov_bounded_queue_test.cpp",
        ],
        deps = ["@xenium//:headers", "@googletest//:gtest"],
        case_filter = "*-*.parallel*",
        shard_count = 4,
        rounds = 20,
    )

    ltest_gtest(
        name = "xenium_structures",
        srcs = [
            "@xenium//:test/michael_scott_queue_test.cpp",
            "@xenium//:test/chase_work_stealing_deque_test.cpp",
            "@xenium//:test/seqlock_test.cpp",
            "@xenium//:test/left_right_test.cpp",
            "@googletest//:googletest/src/gtest_main.cc",
        ],
        deps = ["@xenium//:headers", "@googletest//:gtest"],
        case_filter = "*-*.parallel_usage",
        shard_count = 27,
        rounds = 1,
    )

    [
        ltest_prebuilt_suite(
            name = "xenium_" + suite + "_parallel",
            binary = ":xenium_structures_instrumented",
            discovery = ":xenium_structures_discovery",
            framework = "gtest",
            case_filter = case,
            strategies = [],
            rounds = 1,
            tags = [] if suite == "left_right" else ["manual"],
        )
        for suite, case in [("seqlock", "SeqLock.parallel_usage"), ("left_right", "LeftRight.parallel_usage")]
    ]

    ltest_gtest(
        name = "xenium_reclamation",
        srcs = [
            "@xenium//:test/reclamation/generic_epoch_based_test.cpp",
            "@xenium//:test/reclamation/hazard_eras_test.cpp",
            "@xenium//:test/reclamation/hazard_pointer_test.cpp",
            "@xenium//:test/reclamation/lock_free_ref_count_test.cpp",
            "@xenium//:test/reclamation/quiescent_state_based_test.cpp",
            "@xenium//:test/reclamation/stamp_it_test.cpp",
            "@googletest//:googletest/src/gtest_main.cc",
        ],
        deps = ["@xenium//:headers", "@googletest//:gtest"],
        case_filter = "*-*.parallel_*",
        shard_count = 36,
        rounds = 1,
    )

    ltest_prebuilt_suite(
        name = "xenium_reclamation_parallel",
        binary = ":xenium_reclamation_instrumented",
        discovery = ":xenium_reclamation_discovery",
        framework = "gtest",
        case_filter = "LockFreeRefCount.parallel_allocation_and_deallocation_of_nodes",
        strategies = [],
        rounds = 1,
        tags = ["manual"],
    )

    ltest_concurrency_programs(PROGRAMS)

    ltest_concurrency_profiles(PROFILES)
