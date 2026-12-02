"""Pinned concurrencpp build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_cc_library(
        name = "concurrencpp_library",
        srcs = ["@concurrencpp//:sources"],
        deps = ["@concurrencpp//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "concurrencpp_test_infra",
        srcs = ["@concurrencpp//:test_infra_sources"],
        deps = ["@concurrencpp//:headers", ":concurrencpp_library"],
        testonly = True,
    )

    ltest_executable(
        name = "concurrencpp_inline_executor",
        srcs = ["@concurrencpp//:test/source/tests/executor_tests/inline_executor_tests.cpp"],
        deps = [":concurrencpp_library", ":concurrencpp_test_infra"],
        rounds = 1,
    )

    [
        ltest_executable(
            name = "concurrencpp_" + suite,
            srcs = ["@concurrencpp//:test/source/tests/" + source],
            deps = [":concurrencpp_library", ":concurrencpp_test_infra"],
            rounds = 1,
        )
        for suite, source in [
            ("task", "task_tests.cpp"),
            ("generator", "result_tests/generator_tests.cpp"),
            ("make_result", "result_tests/make_result_tests.cpp"),
        ]
    ]

    native.cc_library(
        name = "concurrency_concurrencpp_native_library",
        srcs = ["@concurrencpp//:sources"],
        deps = ["@concurrencpp//:headers"],
        testonly = True,
    )

    native.cc_library(
        name = "concurrency_concurrencpp_engine",
        srcs = ["@concurrencpp//:test/source/infra/assertions.cpp", "@concurrencpp//:test/source/infra/tester.cpp"],
        deps = ["@concurrencpp//:headers"],
        testonly = True,
    )

    native.cc_library(
        name = "concurrency_concurrencpp_native_utilities",
        srcs = ["@concurrencpp//:test/source/utils/object_observer.cpp"],
        deps = ["@concurrencpp//:headers", ":concurrency_concurrencpp_native_library"],
        testonly = True,
    )

    ltest_cc_library(
        name = "concurrency_concurrencpp_utilities",
        srcs = ["@concurrencpp//:test/source/utils/object_observer.cpp"],
        deps = ["@concurrencpp//:headers", ":concurrencpp_library"],
        testonly = True,
    )

    ltest_concurrency_programs(PROGRAMS)

    # Expansion profiles omit tester steps whose native runs create no workers.
    ltest_concurrency_profiles(PROFILES)
