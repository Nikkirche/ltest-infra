"""Shared framework engines and consumer compatibility regressions."""

load(":ltest.bzl", "ltest_executable")

def support_targets():
    """Register shared framework support in the calling package."""
    native.cc_library(
        name = "boost_test_runtime",
        srcs = ["frameworks/boost_test_runtime.cpp"],
        testonly = True,
    )

    native.cc_library(
        name = "boost_test_api",
        hdrs = ["frameworks/boost_test/boost/test/included/unit_test.hpp"],
        strip_include_prefix = "frameworks/boost_test",
        testonly = True,
    )

    ltest_executable(
        name = "stack_compatibility",
        srcs = ["tests/large_stack.c"],
        deps = [],
        rounds = 1,
        framework = "executable",
    )
