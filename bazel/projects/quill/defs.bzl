"""Pinned quill build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_doctest", "ltest_prebuilt_suite")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "quill_doctest_runtime",
        srcs = ["@quill//:test/misc/TestMain.cpp"],
        deps = ["@quill//:headers"],
        copts = ["-Dmain=ltest_doctest_main"],
        testonly = True,
    )

    [
        ltest_doctest(
            name = "quill_" + suite,
            srcs = ["frameworks/doctest_main.cpp", "@quill//:test/unit_tests/" + source + "Test.cpp"],
            deps = ["@quill//:headers", ":quill_doctest_runtime"],
            case_filter = case_filter,
            shard_count = shards,
            rounds = 20,
        )
        for suite, source, shards, case_filter in [
            ("bounded_queue", "BoundedQueue", 5, "read_write_buffer,bounded_queue_integer_overflow,bounded_queue_prepare*,bounded_queue_write*,oversized*"),
            ("unbounded_queue", "UnboundedQueue", 4, "unbounded_queue_shrink,unbounded_queue_allocation*,unbounded_queue_rounds*"),
            ("sequential_thread_id", "SequentialThreadId", 1, "*"),
        ]
    ]

    [
        ltest_prebuilt_suite(
            name = "quill_" + suite + "_stress",
            binary = ":quill_" + suite + "_instrumented",
            discovery = ":quill_" + suite + "_discovery",
            framework = "doctest",
            case_filter = "*multithreaded*",
            strategies = [],
            rounds = 1,
        )
        for suite in ["bounded_queue", "unbounded_queue"]
    ]
