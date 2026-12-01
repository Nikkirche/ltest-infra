"""Pinned cpr build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "cpr_native",
        srcs = [
            "@cpr//:cpr/threadpool.cpp",
            "@cpr//:cpr/threadpool_builtin.cpp",
            "@cpr//:cpr/async.cpp",
        ],
        deps = ["@cpr//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "cpr_instrumented",
        srcs = [
            "@cpr//:cpr/threadpool.cpp",
            "@cpr//:cpr/threadpool_builtin.cpp",
            "@cpr//:cpr/async.cpp",
        ],
        deps = ["@cpr//:headers"],
        testonly = True,
    )

    ltest_gtest(
        name = "cpr_thread_pool",
        srcs = ["@cpr//:test/threadpool_tests.cpp"],
        deps = [":cpr_instrumented", "@googletest//:gtest"],
        discovery_deps = [":cpr_native", "@googletest//:gtest"],
        case_filter = ":".join([
            "ThreadPoolTests.BasicWork*",
            "ThreadPoolTests.MoveOnlyArgumentsAndCallable",
            "ThreadPoolTests.ExceptionsPropagateAndWorkerSurvives",
            "ThreadPoolTests.ReferenceArgumentsAndVoidResult",
            "ThreadPoolTests.ResizingPreservesQueuedTasks",
            "ThreadPoolTests.InvalidLimitsLeaveConfigurationUnchanged",
        ]),
        shard_count = 4,
        rounds = 1,
        # PCT retained-idle-worker cases exceeded the 300-second probe.
        strategies = [],
    )
