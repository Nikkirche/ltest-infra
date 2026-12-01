"""Pinned h2o build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "h2o_picotest",
        srcs = ["@h2o//:deps/picotest/picotest.c"],
        deps = ["@h2o//:headers"],
        testonly = True,
    )

    ltest_executable(
        name = "h2o_time",
        srcs = ["@h2o//:t/00unit/lib/common/time.c", "//projects/h2o:adapters/h2o_time.c"],
        deps = ["@h2o//:headers", ":h2o_picotest"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "h2o_time_native",
        srcs = ["@h2o//:t/00unit/lib/common/time.c", "//projects/h2o:adapters/h2o_time.c"],
        deps = ["@h2o//:headers", ":h2o_picotest"],
        testonly = True,
        tags = ["manual"],
    )
