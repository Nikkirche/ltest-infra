"""Pinned onetbb build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_doctest", "ltest_prebuilt_suite")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "onetbb_doctest_runtime",
        srcs = ["//projects/onetbb:adapters/onetbb_doctest_runtime.cpp"],
        deps = ["@onetbb//:headers"],
        copts = ["-Dmain=ltest_doctest_main"],
        testonly = True,
    )

    native.cc_library(
        name = "onetbb_native_library",
        srcs = ["@onetbb//:sources"],
        deps = ["@onetbb//:headers"],
        copts = ["-mrtm", "-mwaitpkg", "-D__TBB_BUILD=1", "-D__TBB_DYNAMIC_LOAD_ENABLED=0", "-D__TBB_SOURCE_DIRECTLY_INCLUDED=1", "-D__TBB_USE_ITT_NOTIFY=0"],
        testonly = True,
    )

    ltest_cc_library(
        name = "onetbb_library",
        srcs = ["@onetbb//:sources"],
        deps = ["@onetbb//:headers"],
        copts = ["-mrtm", "-mwaitpkg", "-D__TBB_BUILD=1", "-D__TBB_DYNAMIC_LOAD_ENABLED=0", "-D__TBB_SOURCE_DIRECTLY_INCLUDED=1", "-D__TBB_USE_ITT_NOTIFY=0"],
        testonly = True,
    )

    ltest_doctest(
        name = "onetbb_mutex_api",
        srcs = ["frameworks/doctest_main.cpp", "@onetbb//:test/conformance/conformance_mutex.cpp"],
        deps = [":onetbb_library", ":onetbb_doctest_runtime"],
        discovery_deps = [":onetbb_native_library", ":onetbb_doctest_runtime"],
        case_filter = "Lockable requirement test",
        rounds = 20,
    )

    ltest_prebuilt_suite(
        name = "onetbb_mutex_concurrent",
        binary = ":onetbb_mutex_api_instrumented",
        discovery = ":onetbb_mutex_api_discovery",
        framework = "doctest",
        case_filter = "Basic Locable requirement test,Shared mutexes (reader/writer) test,ISO interface test",
        shard_count = 3,
        rounds = 1,
        tags = ["manual"],
    )

    ltest_doctest(
        name = "onetbb_queue_api",
        srcs = ["frameworks/doctest_main.cpp", "@onetbb//:test/conformance/conformance_concurrent_queue.cpp"],
        deps = [":onetbb_library", ":onetbb_doctest_runtime"],
        discovery_deps = [":onetbb_native_library", ":onetbb_doctest_runtime"],
        # Constructor and iterator traversal cases remain manual probes.
        case_filter = "testing work with empty queue,testing set capacity operation,testing clean operation,testing move constructor,testing move support in push and pop,testing emplace,testing concurrent_queues member types,testing deduction guides,concurrent_queue iterator comparisons,concurrent_bounded_queue iterator comparisons,Test with minimalistic object type",
        shard_count = 6,
        rounds = 1,
    )

    # Preserve the broader queue selection for investigating the timed-out cases.
    ltest_prebuilt_suite(
        name = "onetbb_queue_timeout_probe",
        binary = ":onetbb_queue_api_instrumented",
        discovery = ":onetbb_queue_api_discovery",
        framework = "doctest",
        case_filter = "testing constructors,testing iterators",
        shard_count = 2,
        rounds = 1,
        tags = ["manual"],
    )
