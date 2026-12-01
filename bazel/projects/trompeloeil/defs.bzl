"""Pinned trompeloeil build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_catch2")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_catch2(
        name = "trompeloeil_coroutines",
        srcs = ["frameworks/catch2_main.cpp", "@trompeloeil//:test/compiling_tests.cpp", "@trompeloeil//:test/test_co_mock.cpp"],
        deps = ["@trompeloeil//:headers", "@catch2//:catch2"],
        shard_count = 4,
        rounds = 1,
    )

    ltest_concurrency_programs(PROGRAMS)

    ltest_concurrency_profiles(PROFILES)
