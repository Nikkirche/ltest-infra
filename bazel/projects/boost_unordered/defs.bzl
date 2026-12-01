"""Pinned boost_unordered build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "boost_unordered_exclusive",
        srcs = ["@boost_unordered//:test/cfoa/rw_spinlock_test2.cpp"],
        deps = ["@boost_unordered//:headers"],
        rounds = 1,
    )

    native.cc_binary(
        name = "boost_unordered_exclusive_native",
        srcs = ["@boost_unordered//:test/cfoa/rw_spinlock_test2.cpp"],
        deps = ["@boost_unordered//:headers"],
        testonly = True,
        tags = ["manual"],
    )

    ltest_executable(
        name = "boost_unordered_shared",
        srcs = ["@boost_unordered//:test/cfoa/rw_spinlock_test5.cpp"],
        deps = ["@boost_unordered//:headers"],
        rounds = 1,
    )

    native.cc_binary(
        name = "boost_unordered_shared_native",
        srcs = ["@boost_unordered//:test/cfoa/rw_spinlock_test5.cpp"],
        deps = ["@boost_unordered//:headers"],
        testonly = True,
        tags = ["manual"],
    )
