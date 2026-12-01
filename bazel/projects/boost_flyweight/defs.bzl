"""Pinned boost_flyweight build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    # Second ten-project expansion: original upstream assertion tests.

    ltest_executable(
        name = "boost_flyweight_basic",
        srcs = [
            "@boost_flyweight//:test/test_basic_main.cpp",
            "@boost_flyweight//:test/test_basic.cpp",
        ],
        deps = ["@boost_flyweight//:headers"],
        rounds = 1,
    )

    native.cc_binary(
        name = "boost_flyweight_basic_native",
        srcs = [
            "@boost_flyweight//:test/test_basic_main.cpp",
            "@boost_flyweight//:test/test_basic.cpp",
        ],
        deps = ["@boost_flyweight//:headers"],
        testonly = True,
        tags = ["manual"],
    )
