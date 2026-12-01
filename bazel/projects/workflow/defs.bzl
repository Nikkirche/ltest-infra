"""Pinned workflow build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "workflow_uri_parser_native_library",
        srcs = ["@workflow//:src/util/URIParser.cc", "@workflow//:src/util/StringUtil.cc"],
        deps = ["@workflow//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "workflow_uri_parser_library",
        srcs = ["@workflow//:src/util/URIParser.cc", "@workflow//:src/util/StringUtil.cc"],
        deps = ["@workflow//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_gtest(
        name = "workflow_uri_parser",
        srcs = ["@workflow//:test/uriparser_unittest.cc", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@workflow//:headers", ":workflow_uri_parser_library", "@googletest//:gmock"],
        discovery_deps = ["@workflow//:headers", ":workflow_uri_parser_native_library", "@googletest//:gmock"],
        case_filter = "*",
        rounds = 1,
        shard_count = 1,
    )
