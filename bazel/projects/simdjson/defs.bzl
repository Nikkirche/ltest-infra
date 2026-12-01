"""Pinned simdjson build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "simdjson_native_library",
        srcs = ["@simdjson//:src/simdjson.cpp", "@simdjson//:tests/dom/document_stream_tests.cpp"],
        deps = ["@simdjson//:headers"],
        copts = ["-Dmain=ltest_simdjson_original_main"],
        testonly = True,
    )

    ltest_cc_library(
        name = "simdjson_library",
        srcs = ["@simdjson//:src/simdjson.cpp", "@simdjson//:tests/dom/document_stream_tests.cpp"],
        deps = ["@simdjson//:headers"],
        copts = ["-Dmain=ltest_simdjson_original_main"],
        testonly = True,
    )

    ltest_gtest(
        name = "simdjson_stream",
        srcs = ["@simdjson//:stream_adapter", "@googletest//:googletest/src/gtest_main.cc"],
        deps = [":simdjson_library", "@googletest//:gtest"],
        discovery_deps = [":simdjson_native_library", "@googletest//:gtest"],
        case_filter = "SimdjsonStream.stress_data_race*:SimdjsonStream.whitespace_only_middle_batch:SimdjsonStream.simple_example:SimdjsonStream.test_current_index:SimdjsonStream.single_document*:SimdjsonStream.source_scalar_before_truncated",
        shard_count = 8,
        rounds = 1,
        # Full upstream index test takes about 280 seconds with random scheduling.
        timeout = "long",
    )
