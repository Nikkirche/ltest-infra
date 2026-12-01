"""Pinned drogon build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "drogon_native_test_engine",
        srcs = ["@drogon//:lib/src/drogon_test.cc", "@drogon//:lib/src/DrClassMap.cc", "@trantor//:native_test_engine_sources"],
        deps = ["@drogon//:headers", "@trantor//:headers"],
        testonly = True,
    )

    ltest_executable(
        name = "drogon_ostream",
        srcs = ["@drogon//:lib/tests/unittests/OStringStreamTest.cc", "//projects/drogon:adapters/drogon_main.cpp"],
        deps = ["@drogon//:headers", ":drogon_native_test_engine", "@trantor//:headers"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "drogon_ostream_native",
        srcs = ["@drogon//:lib/tests/unittests/OStringStreamTest.cc", "//projects/drogon:adapters/drogon_main.cpp"],
        deps = ["@drogon//:headers", ":drogon_native_test_engine", "@trantor//:headers"],
        testonly = True,
        tags = ["manual"],
    )
