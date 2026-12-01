"""Pinned boost_container build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "boost_container_resources",
        srcs = ["@boost_container//:test/global_resource_test.cpp"],
        deps = ["@boost_container//:headers"],
        rounds = 1,
    )

    native.cc_binary(
        name = "boost_container_resources_native",
        srcs = ["@boost_container//:test/global_resource_test.cpp"],
        deps = ["@boost_container//:headers"],
        testonly = True,
        tags = ["manual"],
    )
