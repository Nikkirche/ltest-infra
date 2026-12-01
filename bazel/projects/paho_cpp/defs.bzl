"""Pinned paho_cpp build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_catch2")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_catch2(
        name = "paho_buffer_ref",
        srcs = ["@paho_cpp//:test/unit/test_buffer_ref.cpp", "frameworks/catch2_main.cpp"],
        deps = ["@paho_cpp//:headers", "@catch2//:catch2"],
        discovery_deps = ["@paho_cpp//:headers", "@catch2//:catch2"],
        case_filter = "*",
        rounds = 1,
        shard_count = 4,
    )
