"""Pinned kdbindings build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_doctest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "kdbindings_evaluator_engine",
        srcs = ["//projects/kdbindings:adapters/kdbindings_engine.cpp"],
        deps = ["@doctest//:doctest"],
        testonly = True,
    )

    ltest_doctest(
        name = "kdbindings_evaluator",
        srcs = ["@kdbindings//:tests/signal/tst_signal.cpp", "frameworks/doctest_main.cpp"],
        deps = ["@kdbindings//:headers", "@doctest//:doctest", ":kdbindings_evaluator_engine"],
        discovery_deps = ["@kdbindings//:headers", "@doctest//:doctest", ":kdbindings_evaluator_engine"],
        case_filter = "ConnectionEvaluator",
        rounds = 1,
        shard_count = 1,
    )
