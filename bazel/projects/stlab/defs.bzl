"""Pinned stlab build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_cc_library", "ltest_doctest")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "stlab_native_library",
        srcs = ["@stlab_execution//:sources"],
        deps = ["@stlab//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "stlab_library",
        srcs = ["@stlab_execution//:sources"],
        deps = ["@stlab//:headers"],
        testonly = True,
    )

    # Retain the upstream main's pre_exit() after running selected cases.
    native.cc_library(
        name = "stlab_doctest_runtime",
        srcs = ["@stlab//:test/main.cpp"],
        deps = ["@stlab//:headers", "@doctest//:doctest"],
        copts = ["-Dmain=ltest_doctest_main"],
        testonly = True,
    )

    ltest_doctest(
        name = "stlab_serial_queue",
        srcs = ["frameworks/doctest_main.cpp", "@stlab//:test/serial_queue_test.cpp"],
        deps = [":stlab_library", ":stlab_doctest_runtime", "@doctest//:doctest"],
        discovery_deps = [":stlab_native_library", ":stlab_doctest_runtime", "@doctest//:doctest"],
        rounds = 1,
        tags = ["manual"],
    )

    ltest_doctest(
        name = "stlab_futures",
        srcs = ["frameworks/doctest_main.cpp", "@stlab//:test/future_tests.cpp"],
        deps = [":stlab_library", ":stlab_doctest_runtime", "@doctest//:doctest"],
        discovery_deps = [":stlab_native_library", ":stlab_doctest_runtime", "@doctest//:doctest"],
        case_filter = "future_wait_copyable_value,future_wait_moveonly_value,future_wait_void,future_wait_copyable_value_error_case,future_wait_moveonly_value_error_case,future_wait_void_error_case",
        shard_count = 6,
        rounds = 1,
    )

    ltest_concurrency_profiles(PROFILES)
