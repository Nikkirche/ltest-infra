"""Pinned boost_filesystem build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    # Thirty-one additional upstream repository profiles.

    native.cc_library(
        name = "boost_filesystem_paths_native_library",
        srcs = [
            "@boost_filesystem//:src/utf8_codecvt_facet.cpp",
            "@boost_filesystem//:src/directory.cpp",
            "@boost_filesystem//:src/unique_path.cpp",
            "@boost_filesystem//:src/windows_file_codecvt.cpp",
            "@boost_filesystem//:src/operations.cpp",
            "@boost_filesystem//:src/path_traits.cpp",
            "@boost_filesystem//:src/portability.cpp",
            "@boost_filesystem//:src/exception.cpp",
            "@boost_filesystem//:src/codecvt_error_category.cpp",
            "@boost_filesystem//:src/path.cpp",
        ],
        deps = ["@boost_filesystem//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "boost_filesystem_paths_library",
        srcs = [
            "@boost_filesystem//:src/utf8_codecvt_facet.cpp",
            "@boost_filesystem//:src/directory.cpp",
            "@boost_filesystem//:src/unique_path.cpp",
            "@boost_filesystem//:src/windows_file_codecvt.cpp",
            "@boost_filesystem//:src/operations.cpp",
            "@boost_filesystem//:src/path_traits.cpp",
            "@boost_filesystem//:src/portability.cpp",
            "@boost_filesystem//:src/exception.cpp",
            "@boost_filesystem//:src/codecvt_error_category.cpp",
            "@boost_filesystem//:src/path.cpp",
        ],
        deps = ["@boost_filesystem//:headers"],
        testonly = True,
    )

    ltest_executable(
        name = "boost_filesystem_paths",
        srcs = ["@boost_filesystem//:test/path_unit_test.cpp"],
        deps = ["@boost_filesystem//:headers", ":boost_filesystem_paths_library"],
        rounds = 1,
    )

    native.cc_binary(
        name = "boost_filesystem_paths_native",
        srcs = ["@boost_filesystem//:test/path_unit_test.cpp"],
        deps = ["@boost_filesystem//:headers", ":boost_filesystem_paths_native_library"],
        testonly = True,
        tags = ["manual"],
    )
