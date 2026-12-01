"""Pinned boost_regex build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "boost_regex_quick_native_library",
        srcs = [
            "@boost_regex//:src/regex_debug.cpp",
            "@boost_regex//:src/posix_api.cpp",
            "@boost_regex//:src/static_mutex.cpp",
            "@boost_regex//:src/wide_posix_api.cpp",
            "@boost_regex//:src/regex.cpp",
        ],
        deps = ["@boost_regex//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "boost_regex_quick_library",
        srcs = [
            "@boost_regex//:src/regex_debug.cpp",
            "@boost_regex//:src/posix_api.cpp",
            "@boost_regex//:src/static_mutex.cpp",
            "@boost_regex//:src/wide_posix_api.cpp",
            "@boost_regex//:src/regex.cpp",
        ],
        deps = ["@boost_regex//:headers"],
        testonly = True,
    )

    ltest_executable(
        name = "boost_regex_quick",
        srcs = ["@boost_regex//:test/quick.cpp"],
        deps = ["@boost_regex//:headers", ":boost_regex_quick_library"],
        rounds = 1,
    )

    native.cc_binary(
        name = "boost_regex_quick_native",
        srcs = ["@boost_regex//:test/quick.cpp"],
        deps = ["@boost_regex//:headers", ":boost_regex_quick_native_library"],
        testonly = True,
        tags = ["manual"],
    )
