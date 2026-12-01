"""Pinned boost_url build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "boost_url_ipv4_engine",
        srcs = ["@boost_url//:extra/test_main.cpp"],
        deps = ["@boost_url//:headers"],
        copts = ["-Dmain=ltest_boost_url_main"],
        testonly = True,
    )

    native.cc_library(
        name = "boost_url_ipv4_native_library",
        srcs = ["@boost_url//:src/src.cpp"],
        deps = ["@boost_url//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "boost_url_ipv4_library",
        srcs = ["@boost_url//:src/src.cpp"],
        deps = ["@boost_url//:headers"],
        testonly = True,
    )

    ltest_executable(
        name = "boost_url_ipv4",
        srcs = ["//projects/boost_url:adapters/boost_url_main.cpp", "@boost_url//:test/unit/ipv4_address.cpp"],
        deps = ["@boost_url//:headers", ":boost_url_ipv4_engine", ":boost_url_ipv4_library"],
        rounds = 1,
    )

    native.cc_binary(
        name = "boost_url_ipv4_native",
        srcs = ["//projects/boost_url:adapters/boost_url_main.cpp", "@boost_url//:test/unit/ipv4_address.cpp"],
        deps = ["@boost_url//:headers", ":boost_url_ipv4_engine", ":boost_url_ipv4_native_library"],
        testonly = True,
        tags = ["manual"],
    )
