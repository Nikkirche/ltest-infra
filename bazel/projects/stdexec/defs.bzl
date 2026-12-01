"""Pinned stdexec build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_catch2")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_catch2(
        name = "stdexec_stop_and_queue",
        srcs = [
            "frameworks/catch2_main.cpp",
            "@stdexec//:test/exec/test_unless_stop_requested.cpp",
            "@stdexec//:test/exec/test_atomic_intrusive_queue.cpp",
            "@stdexec//:test/exec/async_scope/test_stop.cpp",
        ],
        deps = ["@stdexec//:headers", "@stdexec_catch2//:catch2"],
        shard_count = 5,
        rounds = 20,
    )
