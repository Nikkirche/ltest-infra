"""Pinned atomic_queue build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_executable")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "atomic_queue_functional",
        srcs = [
            "@atomic_queue//:src/tests.cc",
            "frameworks/boost_test_main.cpp",
        ],
        deps = ["@atomic_queue//:headers", ":boost_test_runtime"],
        rounds = 1,
        strategies = [],
        app_args = [
            "--run_test=!stress*",
            "--catch_system_errors=no",
            "--report_level=short",
            "--log_level=test_suite",
        ],
    )

    ltest_concurrency_programs(PROGRAMS)

    ltest_concurrency_profiles(PROFILES)
