"""Pinned entt build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "entt_dispatch",
        srcs = [
            "@entt//:test/entt/core/monostate.cpp",
            "@entt//:test/entt/signal/dispatcher.cpp",
            "@entt//:test/entt/signal/emitter.cpp",
            "@googletest//:googletest/src/gtest_main.cc",
        ],
        deps = ["@entt//:headers", "@googletest//:gtest"],
        shard_count = 8,
        rounds = 1,
    )
