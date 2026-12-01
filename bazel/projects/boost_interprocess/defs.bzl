"""Pinned boost_interprocess build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_executable")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "boost_interprocess_mutex",
        srcs = ["@boost_interprocess//:test/mutex_test.cpp"],
        deps = ["@boost_interprocess//:headers"],
        rounds = 1,
        strategies = [],
        tags = ["manual"],
    )

    native.cc_binary(
        name = "boost_interprocess_mutex_native",
        srcs = ["@boost_interprocess//:test/mutex_test.cpp"],
        deps = ["@boost_interprocess//:headers"],
        testonly = True,
        tags = ["manual"],
    )

    ltest_executable(
        name = "boost_interprocess_spin_mutex",
        srcs = ["@boost_interprocess//:test/spin_mutex_test.cpp"],
        deps = ["@boost_interprocess//:headers"],
        rounds = 1,
    )

    native.cc_binary(
        name = "boost_interprocess_spin_mutex_native",
        srcs = ["@boost_interprocess//:test/spin_mutex_test.cpp"],
        deps = ["@boost_interprocess//:headers"],
        testonly = True,
        tags = ["manual"],
    )

    ltest_executable(
        name = "boost_interprocess_semaphore",
        srcs = ["@boost_interprocess//:test/semaphore_test.cpp"],
        deps = ["@boost_interprocess//:headers"],
        rounds = 1,
        # PCT exposes the early-timeout approximation in timed semaphore locking.
        strategies = [],
    )

    native.cc_binary(
        name = "boost_interprocess_semaphore_native",
        srcs = ["@boost_interprocess//:test/semaphore_test.cpp"],
        deps = ["@boost_interprocess//:headers"],
        testonly = True,
        tags = ["manual"],
    )

    ltest_concurrency_profiles(PROFILES)
