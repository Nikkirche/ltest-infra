"""Pinned zstd build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_gtest(
        name = "zstd_work_queues",
        srcs = ["@zstd//:contrib/pzstd/utils/test/ThreadPoolTest.cpp", "@zstd//:contrib/pzstd/utils/test/WorkQueueTest.cpp", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@zstd//:headers", "@googletest//:gmock"],
        discovery_deps = ["@zstd//:headers", "@googletest//:gmock"],
        case_filter = "ThreadPool.Ordering:ThreadPool.AllJobsFinished:WorkQueue.SingleThreaded:WorkQueue.SPSC:WorkQueue.SPMC:WorkQueue.MPMC:WorkQueue.BoundedSizeWorks:WorkQueue.BoundedSizeMPMC",
        rounds = 20,
        shard_count = 4,
    )
