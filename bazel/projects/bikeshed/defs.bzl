"""Pinned bikeshed build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(name = "bikeshed_nadir_native", srcs = ["@nadir//:src/nadir.cpp"], deps = ["@nadir//:headers"], testonly = True)

    ltest_cc_library(name = "bikeshed_nadir_instrumented", srcs = ["@nadir//:src/nadir.cpp"], deps = ["@nadir//:headers"], testonly = True)

    native.cc_library(
        name = "bikeshed_engine",
        srcs = ["//projects/bikeshed:adapters/bikeshed_engine.cpp"],
        deps = ["@bikeshed//:headers"],
        testonly = True,
    )

    ltest_executable(
        name = "bikeshed_tasks",
        srcs = ["@bikeshed//:test/test.cpp", "@bikeshed//:test/test_c99.c", "//projects/bikeshed:adapters/bikeshed_main.cpp"],
        deps = ["@bikeshed//:headers", "@nadir//:headers", ":bikeshed_engine", ":bikeshed_nadir_instrumented"],
        rounds = 1,
        framework = "executable",
        app_args = ["--test-filter", "Bikeshed.SingleTask"],
    )

    native.cc_binary(
        name = "bikeshed_tasks_native",
        srcs = ["@bikeshed//:test/test.cpp", "@bikeshed//:test/test_c99.c", "//projects/bikeshed:adapters/bikeshed_main.cpp"],
        deps = ["@bikeshed//:headers", "@nadir//:headers", ":bikeshed_engine", ":bikeshed_nadir_native"],
        testonly = True,
        tags = ["manual"],
    )
