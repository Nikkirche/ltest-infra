"""Pinned boost_geometry build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "boost_geometry_points",
        srcs = ["frameworks/boost_test_main.cpp", "//projects/boost_geometry:adapters/geometry_points.cpp"],
        deps = ["@boost_geometry//:headers", ":boost_test_runtime"],
        rounds = 1,
        app_args = [
            "--catch_system_errors=no",
            "--report_level=short",
            "--log_level=test_suite",
            "--color_output=no",
        ],
    )

    native.cc_binary(
        name = "boost_geometry_points_native",
        srcs = ["frameworks/boost_test_main.cpp", "//projects/boost_geometry:adapters/geometry_points.cpp"],
        deps = ["@boost_geometry//:headers", ":boost_test_runtime"],
        testonly = True,
        tags = ["manual"],
    )
