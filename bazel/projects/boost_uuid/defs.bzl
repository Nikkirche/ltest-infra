"""Pinned boost_uuid build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "boost_uuid_v1",
        srcs = ["@boost_uuid//:test/test_time_generator_v1_3.cpp"],
        deps = ["@boost_uuid//:headers"],
        rounds = 1,
    )

    native.cc_binary(
        name = "boost_uuid_v1_native",
        srcs = ["@boost_uuid//:test/test_time_generator_v1_3.cpp"],
        deps = ["@boost_uuid//:headers"],
        testonly = True,
        tags = ["manual"],
    )

    ltest_executable(
        name = "boost_uuid_v6",
        srcs = ["@boost_uuid//:test/test_time_generator_v6_3.cpp"],
        deps = ["@boost_uuid//:headers"],
        rounds = 1,
    )

    native.cc_binary(
        name = "boost_uuid_v6_native",
        srcs = ["@boost_uuid//:test/test_time_generator_v6_3.cpp"],
        deps = ["@boost_uuid//:headers"],
        testonly = True,
        tags = ["manual"],
    )
