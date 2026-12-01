"""Pinned boost_sml build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_executable")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "boost_sml_thread_safe_engine",
        srcs = ["//projects/boost_sml:adapters/sml_engine.cpp"],
        hdrs = ["//projects/boost_sml:adapters/sml_test.hpp"],
        testonly = True,
    )

    ltest_executable(
        name = "boost_sml_thread_safe",
        srcs = [
            "//projects/boost_sml:adapters/boost_sml_main.cpp",
            "//projects/boost_sml:adapters/sml_cases.cpp",
        ],
        deps = ["@boost_sml//:headers", ":boost_sml_thread_safe_engine"],
        rounds = 20,
        app_args = ["process_the_same_event"],
    )

    native.cc_binary(
        name = "boost_sml_thread_safe_native",
        srcs = [
            "//projects/boost_sml:adapters/boost_sml_main.cpp",
            "//projects/boost_sml:adapters/sml_cases.cpp",
        ],
        deps = ["@boost_sml//:headers", ":boost_sml_thread_safe_engine"],
        testonly = True,
        tags = ["manual"],
    )

    ltest_concurrency_profiles(PROFILES)
