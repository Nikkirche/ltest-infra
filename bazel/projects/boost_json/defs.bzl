"""Pinned boost_json build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "boost_json_errors_engine",
        srcs = ["@boost_json//:test/main.cpp"],
        deps = ["@boost_json//:headers"],
        copts = ["-Dmain=ltest_boost_json_main"],
        testonly = True,
    )

    native.cc_library(
        name = "boost_json_errors_native_library",
        srcs = ["@boost_json//:src/src.cpp"],
        deps = ["@boost_json//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "boost_json_errors_library",
        srcs = ["@boost_json//:src/src.cpp"],
        deps = ["@boost_json//:headers"],
        testonly = True,
    )

    ltest_executable(
        name = "boost_json_errors",
        srcs = ["//projects/boost_json:adapters/boost_json_main.cpp", "@boost_json//:test/error.cpp"],
        deps = ["@boost_json//:headers", ":boost_json_errors_engine", ":boost_json_errors_library"],
        rounds = 1,
    )

    native.cc_binary(
        name = "boost_json_errors_native",
        srcs = ["//projects/boost_json:adapters/boost_json_main.cpp", "@boost_json//:test/error.cpp"],
        deps = [
            "@boost_json//:headers",
            ":boost_json_errors_engine",
            ":boost_json_errors_native_library",
        ],
        testonly = True,
        tags = ["manual"],
    )
