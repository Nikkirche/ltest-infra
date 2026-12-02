"""Pinned boost_atomic build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_executable")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    [
        ltest_executable(
            name = "boost_atomic_" + suite,
            srcs = ["@boost_atomic//:test/" + suite + ".cpp"],
            deps = ["@boost_atomic//:headers"],
            rounds = 1 if suite.startswith("wait") else 20,
            tags = ["manual"] if suite.startswith("wait") else [],
        )
        for suite in ["atomic_api", "atomic_ref_api", "lockfree", "wait_api", "wait_ref_api"]
    ]

    [
        native.cc_binary(
            name = "boost_atomic_" + suite + "_native",
            srcs = ["@boost_atomic//:test/" + suite + ".cpp"],
            deps = ["@boost_atomic//:headers"],
            testonly = True,
            tags = ["manual"],
        )
        for suite in ["wait_api", "wait_ref_api"]
    ]

    ltest_concurrency_programs(PROGRAMS)

    # IPC wait tests need separate process modeling and stay outside this
    # same-process selection; inline assembly remains opaque to LLVM.
    ltest_concurrency_profiles(PROFILES)
