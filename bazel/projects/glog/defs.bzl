"""Pinned glog build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "glog_stl_logging_native_library",
        srcs = ["@glog//:src/demangle.cc", "@glog//:src/logging.cc", "@glog//:src/raw_logging.cc", "@glog//:src/signalhandler.cc", "@glog//:src/symbolize.cc", "@glog//:src/utilities.cc", "@glog//:src/vlog_is_on.cc", "@glog//:src/flags.cc", "@glog//:src/stacktrace.cc"],
        deps = ["@glog//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "glog_stl_logging_library",
        srcs = ["@glog//:src/demangle.cc", "@glog//:src/logging.cc", "@glog//:src/raw_logging.cc", "@glog//:src/signalhandler.cc", "@glog//:src/symbolize.cc", "@glog//:src/utilities.cc", "@glog//:src/vlog_is_on.cc", "@glog//:src/flags.cc", "@glog//:src/stacktrace.cc"],
        deps = ["@glog//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_executable(
        name = "glog_stl_logging",
        srcs = ["@glog//:src/stl_logging_unittest.cc"],
        deps = ["@glog//:headers", ":glog_stl_logging_library"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "glog_stl_logging_native",
        srcs = ["@glog//:src/stl_logging_unittest.cc"],
        deps = ["@glog//:headers", ":glog_stl_logging_native_library"],
        testonly = True,
        tags = ["manual"],
    )
