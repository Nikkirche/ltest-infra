"""Pinned nanolog_stanford build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "nanolog_packer",
        srcs = ["@nanolog_stanford//:runtime/PackerTest.cc", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@nanolog_stanford//:headers", "@googletest//:gmock"],
        discovery_deps = ["@nanolog_stanford//:headers", "@googletest//:gmock"],
        case_filter = "PackerTest.packUnsignedIntegers:PackerTest.packSignedIntegers:PackerTest.unpack_int:PackerTest.unpack_pointer:PackerTest.unpack_uint64_t:PackerTest.unpack_ptrdiff:PackerTest.packFloating:PackerTest.unpack_floating:PackerTest.getSizeOfPackedValues:PackerTest.nibbler",
        rounds = 1,
        shard_count = 4,
    )
