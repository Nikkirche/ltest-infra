"""Pinned libplctag build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "libplctag_platform_strings_native_library",
        srcs = ["@libplctag//:src/platform/posix/platform.c", "@libplctag//:src/utils/debug.c", "@libplctag//:src/utils/atomic_utils.c", "@libplctag//:src/utils/debug_module_names.c"],
        deps = ["@libplctag//:headers"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        testonly = True,
    )

    ltest_cc_library(
        name = "libplctag_platform_strings_library",
        srcs = ["@libplctag//:src/platform/posix/platform.c", "@libplctag//:src/utils/debug.c", "@libplctag//:src/utils/atomic_utils.c", "@libplctag//:src/utils/debug_module_names.c"],
        deps = ["@libplctag//:headers"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        testonly = True,
    )

    ltest_executable(
        name = "libplctag_platform_strings",
        srcs = ["@libplctag//:src/tests/unit/test_platform_str.c"],
        deps = ["@libplctag//:headers", ":libplctag_platform_strings_library"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "libplctag_platform_strings_native",
        srcs = ["@libplctag//:src/tests/unit/test_platform_str.c"],
        deps = ["@libplctag//:headers", ":libplctag_platform_strings_native_library"],
        testonly = True,
        tags = ["manual"],
    )
