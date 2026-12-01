"""Pinned boost_asio build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_executable")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "boost_asio_pool",
        srcs = ["@boost_asio//:test/thread_pool.cpp"],
        deps = ["@boost_asio//:headers"],
        rounds = 20,
    )

    native.cc_binary(
        name = "boost_asio_pool_native",
        srcs = ["@boost_asio//:test/thread_pool.cpp"],
        deps = ["@boost_asio//:headers"],
        testonly = True,
        tags = ["manual"],
    )

    ltest_concurrency_programs(PROGRAMS)

    ltest_concurrency_profiles(PROFILES)
