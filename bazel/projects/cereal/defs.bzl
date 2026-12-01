"""Pinned cereal build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_doctest", "ltest_prebuilt_suite")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "cereal_doctest_runtime",
        srcs = ["//projects/cereal:adapters/cereal_doctest_runtime.cpp"],
        deps = ["@cereal//:headers"],
        copts = ["-Dmain=ltest_doctest_main"],
        testonly = True,
    )

    ltest_doctest(
        name = "cereal_versioning",
        srcs = ["frameworks/doctest_main.cpp", "@cereal//:versioning_cases"],
        deps = ["@cereal//:headers", ":cereal_doctest_runtime"],
        case_filter = "*versioning*,!*threading",
        shard_count = 4,
        rounds = 1,
    )

    # Alternate scheduling probes retain the unchanged 100-thread workloads.
    ltest_prebuilt_suite(
        name = "cereal_threaded_versioning",
        binary = ":cereal_versioning_instrumented",
        discovery = ":cereal_versioning_discovery",
        framework = "doctest",
        case_filter = "binary_versioning_threading,portable_binary_versioning_threading",
        shard_count = 2,
        rounds = 1,
        tags = ["manual"],
    )

    ltest_prebuilt_suite(
        name = "cereal_threaded_binary",
        binary = ":cereal_versioning_instrumented",
        discovery = ":cereal_versioning_discovery",
        framework = "doctest",
        case_filter = "binary_versioning_threading,portable_binary_versioning_threading",
        shard_count = 2,
        strategies = [],
        rounds = 1,
        # Full upstream 100-thread workloads take about five minutes with RR.
        timeout = "long",
    )

    ltest_concurrency_profiles(PROFILES)
