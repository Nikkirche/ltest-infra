"""Pinned thiefpool build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_doctest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "thiefpool_waiting_engine",
        srcs = ["//projects/thiefpool:adapters/thiefpool_engine.cpp"],
        deps = ["@doctest//:doctest"],
        testonly = True,
    )

    ltest_doctest(
        name = "thiefpool_waiting",
        srcs = ["@thiefpool//:test/thiefpool_test.cpp", "frameworks/doctest_main.cpp"],
        deps = ["@thiefpool//:headers", "@function2//:headers", "@thiefpool_deque//:headers", "@doctest//:doctest", ":thiefpool_waiting_engine"],
        discovery_deps = ["@thiefpool//:headers", "@function2//:headers", "@thiefpool_deque//:headers", "@doctest//:doctest", ":thiefpool_waiting_engine"],
        case_filter = "Heterogenous waiting jobs - 2 thread",
        rounds = 1,
        shard_count = 1,
    )
