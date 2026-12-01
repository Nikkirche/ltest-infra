"""Pinned boost_smart_ptr build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_program_pair")
load("//rules:ltest.bzl", "ltest_executable")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    [
        ltest_executable(
            name = "boost_smart_ptr_" + suite,
            srcs = ["@boost_smart_ptr//:test/" + source + ".cpp"],
            deps = ["@boost_smart_ptr//:headers"],
            rounds = 1 if suite == "atomic_count_mt" else 20,
        )
        for suite, source in [
            ("atomic_shared_ptr", "atomic_sp_test"),
            ("shared_ptr_atomic", "sp_atomic_test"),
            ("atomic_count", "atomic_count_test"),
            ("atomic_count2", "atomic_count_test2"),
            ("spinlock_try", "spinlock_try_test"),
            ("lightweight_thread", "lw_thread_test"),
            ("atomic_count_mt", "atomic_count_mt_test"),
        ]
    ]

    for suite in ["shared_ptr_mt", "weak_ptr_mt", "spinlock_mt", "spinlock_pool_mt"]:
        ltest_program_pair(
            "concurrency_boost_smart_ptr_" + suite,
            ["@boost_smart_ptr//:test/" + suite + "_test.cpp"],
            ["@boost_smart_ptr//:headers"],
        )

    ltest_program_pair(
        "concurrency_boost_smart_ptr_sp_atomic_mt",
        ["@boost_smart_ptr//:extras/test/sp_atomic_mt_test.cpp"],
        ["@boost_smart_ptr//:headers"],
    )

    ltest_concurrency_profiles(PROFILES)
