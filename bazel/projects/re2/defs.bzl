"""Pinned re2 build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest", "ltest_prebuilt_suite")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "re2_test_adapter",
        srcs = ["//projects/re2:adapters/re2_test.cpp"],
        deps = ["@googletest//:gtest"],
        testonly = True,
        tags = ["manual"],
    )

    native.cc_library(
        name = "re2_native_library",
        srcs = ["@re2//:sources"],
        deps = ["@re2//:headers"],
        testonly = True,
        tags = ["manual"],
    )

    ltest_cc_library(
        name = "re2_library",
        srcs = ["@re2//:sources"],
        deps = ["@re2//:headers"],
        testonly = True,
        tags = ["manual"],
    )

    ltest_gtest(
        name = "re2_dfa",
        srcs = ["@re2//:re2/testing/dfa_test.cc", "@re2//:re2/testing/regexp_generator.cc", "@re2//:re2/testing/string_generator.cc", "@googletest//:googletest/src/gtest_main.cc"],
        deps = [":re2_library", ":re2_test_adapter"],
        discovery_deps = [":re2_native_library", ":re2_test_adapter"],
        case_filter = "DFA.*",
        shard_count = 2,
        rounds = 20,
    )

    [
        ltest_prebuilt_suite(
            name = name,
            binary = ":re2_dfa_instrumented",
            discovery = ":re2_dfa_discovery",
            framework = "gtest",
            case_filter = "Multithreaded.BuildEntireDFA",
            rounds = rounds,
            tags = tags,
        )
        for name, rounds, tags in [
            ("re2_concurrent_dfa", 1, []),
            ("re2_concurrent_dfa_stress", 20, ["manual"]),
        ]
    ]

    ltest_concurrency_profiles(PROFILES)
