"""Pinned concurrentqueue build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_minitest")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_minitest(
        name = "moodycamel_concurrentqueue",
        srcs = [
            "@concurrentqueue//:tests/unittests/unittests.cpp",
            "@concurrentqueue//:tests/common/simplethread.cpp",
            "@concurrentqueue//:tests/common/systemtime.cpp",
            "@concurrentqueue//:c_api/concurrentqueue.cpp",
            "@concurrentqueue//:c_api/blockingconcurrentqueue.cpp",
        ],
        deps = ["@concurrentqueue//:headers"],
        # The remaining exclusions exceeded the 60-second one-case probe budget
        # with unchanged upstream workloads.
        case_filter = ",".join([
            "*",
            "!acquire_and_signal",
            "!core_free_list",
            "!core_spmc_hash",
            "!core_thread_local",
            "!enqueue_and_dequeue_a_few",
            "!explicit_strings_threaded",
            "!implicit_producer_churn",
            "!large_traits",
        ]),
        shard_count = 13,
        rounds = 1,
        strategies = [],
        app_args = ["--iterations", "1"],
    )

    ltest_concurrency_programs(PROGRAMS)

    # producer_reuse is excluded: Clang 19 advertises GCC 4.2 compatibility,
    # disabling upstream MOODYCAMEL_CPP11_THREAD_LOCAL_SUPPORTED and its workers.
    ltest_concurrency_profiles(PROFILES)
