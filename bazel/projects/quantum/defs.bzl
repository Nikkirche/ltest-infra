"""Pinned quantum build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "quantum_auxiliary",
        srcs = ["@quantum//:tests/quantum_auxiliary_tests.cpp", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@quantum//:headers", "@googletest//:gmock"],
        discovery_deps = ["@quantum//:headers", "@googletest//:gmock"],
        case_filter = "*",
        rounds = 1,
        shard_count = 2,
    )
