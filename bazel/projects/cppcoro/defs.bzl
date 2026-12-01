"""Pinned cppcoro build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "cppcoro_cancellation_native_library",
        srcs = ["@cppcoro//:cancellation_sources"],
        deps = ["@cppcoro//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "cppcoro_cancellation_library",
        srcs = ["@cppcoro//:cancellation_sources"],
        deps = ["@cppcoro//:headers"],
        testonly = True,
    )

    ltest_executable(
        name = "cppcoro_cancellation",
        srcs = ["@cppcoro//:test/main.cpp", "@cppcoro//:test/cancellation_token_tests.cpp"],
        deps = [":cppcoro_cancellation_library"],
        app_args = ["--dt-test-case-exclude=*performance*", "--dt-no-colors=true"],
        rounds = 1,
    )

    native.cc_binary(
        name = "cppcoro_cancellation_native",
        srcs = ["@cppcoro//:test/main.cpp", "@cppcoro//:test/cancellation_token_tests.cpp"],
        deps = [":cppcoro_cancellation_native_library"],
        testonly = True,
        tags = ["manual"],
    )
