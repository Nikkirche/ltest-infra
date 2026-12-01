"""Pinned boost_sync build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""

    # Boost.Sync's Linux runtime and original thread-exit tests.
    ltest_cc_library(
        name = "boost_sync_library",
        srcs = ["@boost_sync//:src/tss_pthread.cpp"],
        deps = ["@boost_sync//:headers"],
        local_defines = ["BOOST_SYNC_BUILDING=1"],
        testonly = True,
    )

    [
        ltest_executable(
            name = "boost_sync_" + suite,
            srcs = ["@boost_sync//:test/run/" + suite + ".cpp"],
            deps = [":boost_sync_library"],
            rounds = 20 if suite == "at_thread_exit" else 1,
            tags = [] if suite == "at_thread_exit" else ["manual"],
        )
        for suite in ["at_thread_exit", "thread_specific_ptr"]
    ]

    native.cc_library(
        name = "boost_sync_native_library",
        srcs = ["@boost_sync//:src/tss_pthread.cpp"],
        deps = ["@boost_sync//:headers"],
        local_defines = ["BOOST_SYNC_BUILDING=1"],
        testonly = True,
        tags = ["manual"],
    )

    native.cc_binary(
        name = "boost_sync_thread_specific_ptr_native",
        srcs = ["@boost_sync//:test/run/thread_specific_ptr.cpp"],
        deps = [":boost_sync_native_library"],
        testonly = True,
        tags = ["manual"],
    )

    ltest_concurrency_programs(PROGRAMS)

    ltest_concurrency_profiles(PROFILES)
