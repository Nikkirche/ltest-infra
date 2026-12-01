"""Pinned yaml_cpp build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "yaml_cpp_native",
        srcs = ["@yaml_cpp//:sources"],
        deps = ["@yaml_cpp//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "yaml_cpp_library",
        srcs = ["@yaml_cpp//:sources"],
        deps = ["@yaml_cpp//:headers"],
        testonly = True,
    )

    ltest_gtest(
        name = "yaml_cpp_nodes",
        srcs = [
            "@yaml_cpp//:test/binary_test.cpp",
            "@yaml_cpp//:test/ostream_wrapper_test.cpp",
            "@yaml_cpp//:test/integration/clone_node_test.cpp",
            "@googletest//:googletest/src/gtest_main.cc",
        ],
        deps = [":yaml_cpp_library", "@googletest//:gmock"],
        discovery_deps = [":yaml_cpp_native", "@googletest//:gmock"],
        shard_count = 5,
        rounds = 1,
    )
