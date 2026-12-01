"""Pinned foonathan_memory build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_doctest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "foonathan_memory_alignment_engine",
        srcs = ["@foonathan_memory//:test/test.cpp"],
        deps = ["@foonathan_memory//:headers", "@doctest//:doctest"],
        copts = ["-Dmain=ltest_foonathan_memory_main"],
        testonly = True,
    )

    native.cc_library(
        name = "foonathan_memory_alignment_native_library",
        srcs = [
            "@foonathan_memory//:src/detail/align.cpp",
            "@foonathan_memory//:src/detail/assert.cpp",
        ],
        deps = ["@foonathan_memory//:headers", "@doctest//:doctest"],
        testonly = True,
    )

    ltest_cc_library(
        name = "foonathan_memory_alignment_library",
        srcs = [
            "@foonathan_memory//:src/detail/align.cpp",
            "@foonathan_memory//:src/detail/assert.cpp",
        ],
        deps = ["@foonathan_memory//:headers", "@doctest//:doctest"],
        testonly = True,
    )

    ltest_doctest(
        name = "foonathan_memory_alignment",
        srcs = [
            "//projects/foonathan_memory:adapters/foonathan_memory_main.cpp",
            "@foonathan_memory//:test/detail/align.cpp",
        ],
        deps = [
            "@foonathan_memory//:headers",
            "@doctest//:doctest",
            ":foonathan_memory_alignment_engine",
            ":foonathan_memory_alignment_library",
        ],
        discovery_deps = [
            "@foonathan_memory//:headers",
            "@doctest//:doctest",
            ":foonathan_memory_alignment_engine",
            ":foonathan_memory_alignment_native_library",
        ],
        case_filter = "*",
        shard_count = 4,
        rounds = 1,
    )
