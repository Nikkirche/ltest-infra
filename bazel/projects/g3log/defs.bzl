"""Pinned g3log build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "g3log_native_library",
        srcs = ["@g3log//:sources"],
        deps = ["@g3log//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "g3log_library",
        srcs = ["@g3log//:sources"],
        deps = ["@g3log//:headers"],
        testonly = True,
    )

    ltest_gtest(
        name = "g3log_sinks",
        srcs = ["@g3log//:test_unit/test_sink.cpp", "@g3log//:test_unit/testing_helpers.cpp", "@googletest//:googletest/src/gtest_main.cc"],
        deps = [":g3log_library", "@googletest//:gtest"],
        discovery_deps = [":g3log_native_library", "@googletest//:gtest"],
        case_filter = "Sink.OneSink:Sink.OneSinkRemove:ConceptSink.VoidCall__*:ConceptSink.IntCall__*",
        shard_count = 5,
        rounds = 1,
    )

    ltest_concurrency_profiles(PROFILES)
