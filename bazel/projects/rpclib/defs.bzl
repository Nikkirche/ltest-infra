"""Pinned rpclib build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "rpclib_dispatch_native_library",
        srcs = [
            "@rpclib//:lib/rpc/dispatcher.cc",
            "@rpclib//:lib/rpc/this_handler.cc",
            "@rpclib//:lib/rpc/detail/response.cc",
            "@rpclib//:lib/rpc/detail/client_error.cc",
            "@rpclib//:dependencies/src/format.cc",
        ],
        deps = ["@rpclib//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "rpclib_dispatch_library",
        srcs = [
            "@rpclib//:lib/rpc/dispatcher.cc",
            "@rpclib//:lib/rpc/this_handler.cc",
            "@rpclib//:lib/rpc/detail/response.cc",
            "@rpclib//:lib/rpc/detail/client_error.cc",
            "@rpclib//:dependencies/src/format.cc",
        ],
        deps = ["@rpclib//:headers"],
        testonly = True,
    )

    ltest_gtest(
        name = "rpclib_dispatch",
        srcs = [
            "@rpclib//:tests/rpc/dispatcher_test.cc",
            "@googletest//:googletest/src/gtest_main.cc",
        ],
        deps = ["@rpclib//:headers", ":rpclib_dispatch_library", "@googletest//:gmock"],
        discovery_deps = ["@rpclib//:headers", ":rpclib_dispatch_native_library", "@googletest//:gmock"],
        case_filter = "*",
        shard_count = 5,
        rounds = 1,
    )
