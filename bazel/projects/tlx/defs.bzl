"""Pinned tlx build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_executable")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "tlx_semaphore",
        srcs = ["@tlx//:tests/semaphore_test.cpp"],
        deps = ["@tlx//:headers"],
        rounds = 20,
    )

    ltest_executable(
        name = "tlx_barriers",
        srcs = ["@tlx//:tests/thread_barrier_test.cpp", "@tlx//:tlx/cmdline_parser.cpp", "@tlx//:tlx/string/parse_si_iec_units.cpp", "@tlx//:tlx/die/core.cpp"],
        deps = ["@tlx//:headers"],
        rounds = 1,
    )

    ltest_concurrency_programs(PROGRAMS)

    ltest_concurrency_profiles(PROFILES)
