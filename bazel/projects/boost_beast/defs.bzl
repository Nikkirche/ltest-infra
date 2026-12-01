"""Pinned boost_beast build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "beast_test_runtime",
        srcs = ["@boost_beast//:test/lib_test.cpp"],
        deps = ["@boost_beast//:headers"],
        copts = ["-Dmain=ltest_beast_main"],
        testonly = True,
    )

    ltest_executable(
        name = "beast_handlers",
        srcs = [
            "//projects/boost_beast:adapters/beast_main.cpp",
            "@boost_beast//:test/beast/core/saved_handler.cpp",
            "@boost_beast//:test/beast/core/bind_handler.cpp",
        ],
        deps = ["@boost_beast//:headers", ":beast_test_runtime"],
        rounds = 1,
    )

    native.cc_binary(
        name = "beast_handlers_native",
        srcs = [
            "//projects/boost_beast:adapters/beast_main.cpp",
            "@boost_beast//:test/beast/core/saved_handler.cpp",
            "@boost_beast//:test/beast/core/bind_handler.cpp",
        ],
        deps = ["@boost_beast//:headers", ":beast_test_runtime"],
        testonly = True,
        tags = ["manual"],
    )
