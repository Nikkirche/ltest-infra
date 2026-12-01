"""Pinned libfork build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_catch2", "ltest_cc_library", "ltest_prebuilt_suite")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "libfork_deque_native_objects",
        srcs = ["@libfork//:test/source/core/deque.cpp"],
        deps = ["@libfork//:headers", "@stdexec_catch2//:catch2"],
        copts = ["-std=c++23"],
        alwayslink = True,
        testonly = True,
    )

    ltest_cc_library(
        name = "libfork_deque_objects",
        srcs = ["@libfork//:test/source/core/deque.cpp"],
        deps = ["@libfork//:headers", "@stdexec_catch2//:catch2"],
        copts = ["-std=c++23"],
        alwayslink = True,
        testonly = True,
    )

    ltest_catch2(
        name = "libfork_deque",
        srcs = ["frameworks/catch2_main.cpp"],
        deps = [":libfork_deque_objects", "@stdexec_catch2//:catch2"],
        discovery_deps = [":libfork_deque_native_objects", "@stdexec_catch2//:catch2"],
        case_filter = "Single thread as stack,*single consumer",
        shard_count = 2,
        rounds = 20,
    )

    ltest_prebuilt_suite(
        name = "libfork_example",
        binary = ":libfork_deque_instrumented",
        discovery = ":libfork_deque_discovery",
        framework = "catch2",
        case_filter = "Example",
        strategies = [],
        rounds = 1,
    )

    ltest_concurrency_profiles(PROFILES)
