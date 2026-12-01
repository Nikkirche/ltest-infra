"""Pinned dnedic_lockfree build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_catch2")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_catch2(
        name = "dnedic_lockfree",
        srcs = [
            "frameworks/catch2_main.cpp",
            "@dnedic_lockfree//:tests/spsc/queue.cpp",
            "@dnedic_lockfree//:tests/spsc/ring_buf.cpp",
            "@dnedic_lockfree//:tests/spsc/bipartite_buf.cpp",
            "@dnedic_lockfree//:tests/spsc/priority_queue.cpp",
            "@dnedic_lockfree//:tests/mpmc/queue.cpp",
            "@dnedic_lockfree//:tests/mpmc/priority_queue.cpp",
        ],
        deps = ["@dnedic_lockfree//:headers", "@catch2//:catch2"],
        shard_count = 8,
        rounds = 20,
    )
