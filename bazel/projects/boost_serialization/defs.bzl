"""Pinned boost_serialization build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "boost_serialization_base64",
        srcs = ["@boost_serialization//:test/test_iterators_base64.cpp"],
        deps = ["@boost_serialization//:headers", ":boost_filesystem_paths_library"],
        rounds = 1,
    )

    native.cc_binary(
        name = "boost_serialization_base64_native",
        srcs = ["@boost_serialization//:test/test_iterators_base64.cpp"],
        deps = ["@boost_serialization//:headers", ":boost_filesystem_paths_native_library"],
        testonly = True,
        tags = ["manual"],
    )
