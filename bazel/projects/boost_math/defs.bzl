"""Pinned boost_math build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "boost_math_sign",
        srcs = ["frameworks/boost_test_main.cpp", "@boost_math//:test/test_sign.cpp"],
        deps = ["@boost_math//:headers", ":boost_test_runtime"],
        rounds = 1,
        app_args = ["--catch_system_errors=no", "--report_level=short", "--log_level=test_suite"],
    )

    native.cc_binary(
        name = "boost_math_sign_native",
        srcs = ["frameworks/boost_test_main.cpp", "@boost_math//:test/test_sign.cpp"],
        deps = ["@boost_math//:headers", ":boost_test_runtime"],
        testonly = True,
        tags = ["manual"],
    )
