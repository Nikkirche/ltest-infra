"""Pinned log4cplus build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_catch2")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_catch2(
        name = "log4cplus_strings",
        srcs = ["@log4cplus//:src/stringhelper.cxx", "frameworks/catch2_main.cpp"],
        deps = ["@log4cplus//:headers", "@catch2//:catch2"],
        discovery_deps = ["@log4cplus//:headers", "@catch2//:catch2"],
        case_filter = "Strings helpers",
        rounds = 1,
        shard_count = 1,
    )
