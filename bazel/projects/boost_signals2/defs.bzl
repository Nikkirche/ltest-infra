"""Pinned boost_signals2 build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_executable")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    [
        ltest_executable(
            name = "boost_signals2_" + suite,
            srcs = ["@boost_signals2//:test/" + suite + "_test.cpp", "frameworks/boost_test_main.cpp"],
            deps = ["@boost_signals2//:headers", ":boost_thread_library", ":boost_test_api", ":boost_test_runtime"],
            app_args = ["--catch_system_errors=no", "--report_level=short", "--log_level=test_suite"],
            rounds = 20,
        )
        for suite in ["connection", "shared_connection_block", "deadlock_regression", "threading_models"]
    ]

    ltest_concurrency_programs(PROGRAMS)

    ltest_concurrency_profiles(PROFILES)
