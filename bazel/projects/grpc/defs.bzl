"""Pinned grpc build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "grpc_bitset",
        srcs = ["//projects/grpc:adapters/grpc_bitset.cpp", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@grpc//:headers", "@abseil//:headers", "@googletest//:gmock"],
        discovery_deps = ["@grpc//:headers", "@abseil//:headers", "@googletest//:gmock"],
        case_filter = "BitSetTest/*.NoneAtInit:BitSetTest/*.AllSet:ToIntTest.*:EmptyBitSet.*",
        rounds = 1,
        shard_count = 4,
    )
