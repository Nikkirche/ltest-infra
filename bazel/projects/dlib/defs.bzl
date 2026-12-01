"""Pinned dlib build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(name = "dlib_engine", srcs = ["@dlib//:dlib/test/tester.cpp", "@dlib//:dlib/all/source.cpp"], deps = ["@dlib//:headers"], testonly = True)

    ltest_executable(
        name = "dlib_byte_order",
        srcs = ["@dlib//:dlib/test/byte_orderer.cpp", "//projects/dlib:adapters/dlib_byte_order.cpp"],
        deps = ["@dlib//:headers", ":dlib_engine"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "dlib_byte_order_native",
        srcs = ["@dlib//:dlib/test/byte_orderer.cpp", "//projects/dlib:adapters/dlib_byte_order.cpp"],
        deps = ["@dlib//:headers", ":dlib_engine"],
        testonly = True,
        tags = ["manual"],
    )
