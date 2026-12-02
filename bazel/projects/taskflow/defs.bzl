"""Pinned taskflow build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_doctest")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_doctest(
        name = "taskflow_workers",
        srcs = ["@taskflow//:unittests/test_workers.cpp"],
        deps = ["@taskflow//:headers"],
        case_filter = "WorkerInterface.Basics.*",
        shard_count = 4,
    )

    native.cc_library(
        name = "concurrency_taskflow_doctest_runtime",
        srcs = ["//projects/taskflow:adapters/taskflow_doctest_runtime.cpp"],
        deps = ["@taskflow//:headers"],
        testonly = True,
    )

    ltest_concurrency_programs(PROGRAMS)

    # Exclude worker sections block-commented in upstream test_utility.cpp:
    # uuid.*threads and ObjectPool.*threads discover no runnable cases.
    # Other expansion selections omit native cases with no worker creations.
    ltest_concurrency_profiles(PROFILES)
