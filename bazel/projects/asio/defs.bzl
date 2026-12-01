"""Pinned asio build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_executable")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    [
        ltest_executable(
            name = "asio_" + suite,
            srcs = ["@asio//:asio/src/tests/unit/" + suite + ".cpp"],
            deps = ["@asio//:headers"],
            rounds = 20,
        )
        for suite in ["thread_pool", "system_executor"]
    ]

    ltest_concurrency_programs(PROGRAMS)

    ltest_concurrency_profiles(PROFILES)
