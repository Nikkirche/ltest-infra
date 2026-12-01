"""Pinned boost_pool build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "boost_pool_threading",
        srcs = ["@boost_pool//:test/test_threading.cpp"],
        deps = ["@boost_pool//:headers", ":boost_thread_library"],
        rounds = 1,
    )

    native.cc_binary(
        name = "boost_pool_threading_native",
        srcs = ["@boost_pool//:test/test_threading.cpp"],
        deps = ["@boost_pool//:headers", ":boost_thread_native_library"],
        testonly = True,
        tags = ["manual"],
    )
