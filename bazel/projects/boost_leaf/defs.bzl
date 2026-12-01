"""Pinned boost_leaf build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    # Ten-project expansion: compile original upstream tests and reuse the adapters.

    ltest_executable(
        name = "boost_leaf_capture",
        srcs = ["@boost_leaf//:test/capture_result_async_test.cpp"],
        deps = ["@boost_leaf//:headers"],
        rounds = 1,
    )

    native.cc_binary(
        name = "boost_leaf_capture_native",
        srcs = ["@boost_leaf//:test/capture_result_async_test.cpp"],
        deps = ["@boost_leaf//:headers"],
        testonly = True,
        tags = ["manual"],
    )
