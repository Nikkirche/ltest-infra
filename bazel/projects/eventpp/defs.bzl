"""Pinned eventpp build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_executable")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "eventpp_catch2_runtime",
        srcs = ["frameworks/catch2_v2_runtime.cpp"],
        deps = ["@eventpp//:catch2_headers"],
        testonly = True,
    )

    ltest_executable(
        name = "eventpp_functional",
        framework = "catch2-v2",
        srcs = ["frameworks/catch2_v2_main.cpp", "@eventpp//:functional_sources"],
        deps = ["@eventpp//:headers", ":eventpp_catch2_runtime"],
        app_args = ["--reporter=xml", "--use-colour=no", "--order=lex"],
        rounds = 1,
    )

    ltest_executable(
        name = "eventpp_waiter",
        framework = "catch2-v2",
        srcs = ["frameworks/catch2_v2_main.cpp", "@eventpp//:tests/unittest/test_queue_multithread.cpp"],
        deps = ["@eventpp//:headers", ":eventpp_catch2_runtime"],
        app_args = ["*one thread waits", "--reporter=xml", "--use-colour=no", "--order=lex"],
        rounds = 20,
        tags = ["manual"],
    )

    native.cc_binary(
        name = "eventpp_waiter_native",
        srcs = ["frameworks/catch2_v2_main.cpp", "@eventpp//:tests/unittest/test_queue_multithread.cpp"],
        deps = ["@eventpp//:headers", ":eventpp_catch2_runtime"],
        testonly = True,
        tags = ["manual"],
    )

    ltest_concurrency_profiles(PROFILES)
