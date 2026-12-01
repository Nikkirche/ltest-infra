"""Pinned easyloggingpp build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "easyloggingpp_native",
        srcs = ["@easyloggingpp//:src/easylogging++.cc"],
        deps = ["@easyloggingpp//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "easyloggingpp_library",
        srcs = ["@easyloggingpp//:src/easylogging++.cc"],
        deps = ["@easyloggingpp//:headers"],
        testonly = True,
    )

    ltest_gtest(
        name = "easyloggingpp_registry",
        srcs = ["@easyloggingpp//:test/main.cc"],
        deps = [":easyloggingpp_library", "@googletest//:gtest"],
        discovery_deps = [":easyloggingpp_native", "@googletest//:gtest"],
        case_filter = "RegistryTest.*:RegisteredHitCountersTest.*",
        shard_count = 4,
        rounds = 1,
    )
