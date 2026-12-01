"""Pinned libcuckoo build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_acutest", "ltest_prebuilt_suite")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "libcuckoo_acutest_runtime",
        srcs = ["@libcuckoo//:tests/unit-tests/test_runner.cc"],
        deps = ["@libcuckoo//:headers"],
        copts = ["-Dmain=ltest_acutest_main"],
        testonly = True,
    )

    ltest_acutest(
        name = "libcuckoo_unit",
        srcs = ["frameworks/acutest_main.cpp", "@libcuckoo//:test_sources"],
        deps = ["@libcuckoo//:headers", ":libcuckoo_acutest_runtime"],
        case_filter = "*,!test_user_exceptions,!test_resize_rehash_empty_table",
        shard_count = 27,
        rounds = 1,
        strategies = [],
    )

    ltest_prebuilt_suite(
        name = "libcuckoo_resize",
        binary = ":libcuckoo_unit_instrumented",
        discovery = ":libcuckoo_unit_discovery",
        framework = "acutest",
        case_filter = "test_resize_rehash_empty_table",
        rounds = 1,
        strategies = [],
    )

    ltest_prebuilt_suite(
        name = "libcuckoo_user_exceptions",
        binary = ":libcuckoo_unit_instrumented",
        discovery = ":libcuckoo_unit_discovery",
        framework = "acutest",
        case_filter = "test_user_exceptions",
        rounds = 1,
        strategies = [],
    )
