"""Pinned apache_thrift build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "thrift_uuid_native_library",
        srcs = ["@apache_thrift//:lib/cpp/src/thrift/TUuid.cpp"],
        deps = ["@apache_thrift//:headers", ":boost_test_runtime"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "thrift_uuid_library",
        srcs = ["@apache_thrift//:lib/cpp/src/thrift/TUuid.cpp"],
        deps = ["@apache_thrift//:headers", ":boost_test_runtime"],
        copts = [],
        testonly = True,
    )

    ltest_executable(
        name = "thrift_uuid",
        srcs = ["frameworks/boost_test_main.cpp", "//projects/apache_thrift:adapters/thrift_uuid.cpp"],
        deps = ["@apache_thrift//:headers", ":boost_test_runtime", ":thrift_uuid_library"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "thrift_uuid_native",
        srcs = ["frameworks/boost_test_main.cpp", "//projects/apache_thrift:adapters/thrift_uuid.cpp"],
        deps = ["@apache_thrift//:headers", ":boost_test_runtime", ":thrift_uuid_native_library"],
        testonly = True,
        tags = ["manual"],
    )
