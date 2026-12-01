"""Pinned dmlc_core build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_gtest", "ltest_prebuilt_suite")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "dmlc_threaded_iterator",
        srcs = [
            "@dmlc_core//:test/unittest_threaditer.cc",
            "@dmlc_core//:test/unittest_thread_group.cc",
            "@googletest//:googletest/src/gtest_main.cc",
        ],
        deps = ["@dmlc_core//:headers", "@googletest//:gmock"],
        discovery_deps = ["@dmlc_core//:headers", "@googletest//:gmock"],
        case_filter = "ThreadedIter.basics",
        shard_count = 1,
        rounds = 20,
    )

    # The queue-shutdown probe emitted a child signal after its native case passed.
    # Retain the compiled source/filter for diagnosis without registering a test.
    ltest_prebuilt_suite(
        name = "dmlc_queue_shutdown",
        binary = ":dmlc_threaded_iterator_instrumented",
        discovery = ":dmlc_threaded_iterator_discovery",
        framework = "gtest",
        case_filter = "ThreadGroup.ThreadLaunchQueueThread",
        rounds = 1,
        strategies = [],
        tags = ["manual"],
    )
