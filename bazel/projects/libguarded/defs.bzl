"""Pinned libguarded build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles", "ltest_concurrency_programs")
load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")
load(":concurrency.bzl", "PROFILES", "PROGRAMS")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "libguarded_catch2_runtime",
        srcs = ["frameworks/catch2_v2_runtime.cpp"],
        deps = ["@libguarded//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "libguarded_test_objects",
        srcs = [
            "frameworks/catch2_v2_main.cpp",
            "@libguarded//:test/test_lr.cpp",
            "@libguarded//:test/test_ordered.cpp",
        ],
        deps = ["@libguarded//:headers", ":libguarded_catch2_runtime"],
        alwayslink = True,
        testonly = True,
    )

    ltest_executable(
        name = "libguarded_functional",
        framework = "catch2-v2",
        srcs = [],
        deps = [":libguarded_test_objects"],
        app_args = ["*traits,*guarded 1", "--reporter=xml", "--use-colour=no", "--order=lex"],
    )

    ltest_executable(
        name = "libguarded_lr_stress",
        framework = "catch2-v2",
        srcs = [],
        deps = [":libguarded_test_objects"],
        rounds = 1,
        strategies = [],
        app_args = ["LR guarded 2", "--reporter=xml", "--use-colour=no", "--order=lex"],
    )

    ltest_concurrency_programs(PROGRAMS)

    # Expansion excludes complete native cases that create no workers.
    ltest_concurrency_profiles(PROFILES)
