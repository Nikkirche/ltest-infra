"""Pinned boost_lockfree build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_program_pair")
load("//rules:ltest.bzl", "ltest_executable")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    [
        ltest_executable(
            name = "boost_lockfree_" + suite,
            srcs = ["@boost_lockfree//:test/" + suite + "_test.cpp", "frameworks/boost_test_main.cpp"],
            deps = ["@boost_lockfree//:headers", ":boost_test_runtime"],
            rounds = 1 if suite == "freelist" else 20,
            app_args = ["--catch_system_errors=no", "--report_level=short", "--log_level=test_suite"],
            strategies = [] if suite == "freelist" else ["pct"],
        )
        for suite in ["queue", "stack", "spsc_queue", "destructor", "tagged_ptr", "freelist"]
    ]

    native.cc_binary(
        name = "concurrency_boost_lockfree_freelist_native",
        srcs = ["@boost_lockfree//:test/freelist_test.cpp", "frameworks/boost_test_main.cpp"],
        deps = ["@boost_lockfree//:headers", ":boost_test_runtime"],
        testonly = True,
    )

    for suite in ["queue_bounded", "queue_unbounded", "queue_fixedsize", "stack_bounded", "stack_unbounded", "stack_fixedsize", "spsc_queue"]:
        ltest_program_pair(
            "concurrency_boost_lockfree_" + suite,
            ["@boost_lockfree//:test/" + suite + "_stress_test.cpp", "frameworks/boost_test_main.cpp"],
            ["@boost_lockfree//:headers", ":boost_test_runtime"],
        )

    ltest_concurrency_profiles(PROFILES)
