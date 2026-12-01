"""Pinned chaiscript build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "chaiscript_async_lifetime",
        srcs = ["@chaiscript//:unittests/async_engine_lifetime_test.cpp"],
        deps = ["@chaiscript//:headers"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "chaiscript_async_lifetime_native",
        srcs = ["@chaiscript//:unittests/async_engine_lifetime_test.cpp"],
        deps = ["@chaiscript//:headers"],
        testonly = True,
        tags = ["manual"],
    )
