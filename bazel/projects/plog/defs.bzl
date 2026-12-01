"""Pinned plog build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_doctest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "plog_doctest_runtime",
        srcs = ["@plog//:test/Main.cpp"],
        deps = ["@plog//:headers"],
        copts = ["-Dmain=ltest_doctest_main"],
        testonly = True,
    )

    ltest_doctest(
        name = "plog_messages",
        srcs = [
            "frameworks/doctest_main.cpp",
            "@plog//:test/Conditional.cpp",
            "@plog//:test/SimpleTypes.cpp",
            "@plog//:test/StringTypes.cpp",
            "@plog//:test/StdContainers.cpp",
        ],
        deps = ["@plog//:headers", ":plog_doctest_runtime"],
        shard_count = 4,
        rounds = 1,
    )
