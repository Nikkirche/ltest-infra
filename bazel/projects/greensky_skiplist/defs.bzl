"""Pinned greensky_skiplist build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "greensky_containers_native_library",
        srcs = ["@greensky_skiplist//:src/skiplist.cc"],
        deps = ["@greensky_skiplist//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "greensky_containers_library",
        srcs = ["@greensky_skiplist//:src/skiplist.cc"],
        deps = ["@greensky_skiplist//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_executable(
        name = "greensky_containers",
        srcs = ["//projects/greensky_skiplist:adapters/greensky_containers.cpp"],
        deps = ["@greensky_skiplist//:headers", ":greensky_containers_library"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "greensky_containers_native",
        srcs = ["//projects/greensky_skiplist:adapters/greensky_containers.cpp"],
        deps = ["@greensky_skiplist//:headers", ":greensky_containers_native_library"],
        testonly = True,
        tags = ["manual"],
    )
