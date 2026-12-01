"""Pinned csv_parser build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_catch2")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_catch2(
        name = "csv_indexed_pool",
        srcs = ["@csv_parser//:tests/test_indexed_task_pool.cpp", "frameworks/catch2_main.cpp"],
        deps = ["@csv_parser//:headers", "@catch2//:catch2"],
        discovery_deps = ["@csv_parser//:headers", "@catch2//:catch2"],
        case_filter = "*",
        shard_count = 4,
        rounds = 20,
    )
