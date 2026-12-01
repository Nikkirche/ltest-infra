"""Pinned turf build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "turf_mutex",
        srcs = ["@turf//:mutex_main", "@turf//:samples/SynchroTests/MutexTester.cpp"],
        deps = ["@turf//:headers"],
        rounds = 1,
    )

    native.cc_binary(
        name = "turf_mutex_native",
        srcs = ["@turf//:mutex_main", "@turf//:samples/SynchroTests/MutexTester.cpp"],
        deps = ["@turf//:headers"],
        testonly = True,
        tags = ["manual"],
    )
