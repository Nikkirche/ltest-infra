"""Pinned riften_deque build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_doctest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "riften_deque_steal_engine",
        srcs = ["@riften_deque//:test/main.cpp"],
        deps = ["@doctest//:doctest"],
        copts = ["-Dmain=ltest_doctest_main"],
        testonly = True,
    )

    ltest_doctest(
        name = "riften_deque_steal",
        srcs = ["@riften_deque//:test/deque_test.cpp", "frameworks/doctest_main.cpp"],
        deps = ["@riften_deque//:headers", "@doctest//:doctest", ":riften_deque_steal_engine"],
        discovery_deps = ["@riften_deque//:headers", "@doctest//:doctest", ":riften_deque_steal_engine"],
        case_filter = "basic operations*,multiple steals*",
        rounds = 20,
        shard_count = 2,
    )
