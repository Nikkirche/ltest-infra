"""Pinned l4 build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_cc_library(
        name = "l4_library",
        srcs = ["@l4//:src/EpochActionManager.cpp", "@l4//:Unittests/Utils.cpp"],
        deps = ["@l4//:headers"],
        copts = ["-std=c++14"],
        testonly = True,
    )

    ltest_cc_library(
        name = "l4_test_objects",
        srcs = [
            "@l4//:Unittests/Main.cpp",
            "@l4//:Unittests/EpochManagerTest.cpp",
            "frameworks/boost_test_main.cpp",
        ],
        deps = [":l4_library", ":boost_test_runtime"],
        copts = ["-std=c++14"],
        alwayslink = True,
        testonly = True,
    )

    ltest_executable(
        name = "l4_epoch",
        srcs = [],
        deps = [":l4_test_objects"],
        app_args = ["--report_level=short", "--log_level=test_suite", "--catch_system_errors=no"],
        rounds = 20,
    )

    native.cc_library(
        name = "l4_native_library",
        srcs = ["@l4//:sources", "@l4//:Unittests/Utils.cpp"],
        deps = ["@l4//:headers"],
        copts = ["-std=c++14"],
        testonly = True,
        tags = ["manual"],
    )

    native.cc_binary(
        name = "l4_hash_table_native_probe",
        srcs = ["@l4//:Unittests/Main.cpp", "@l4//:Unittests/ReadWriteHashTableTest.cpp", "frameworks/boost_test_main.cpp"],
        deps = [":l4_native_library", ":boost_test_runtime"],
        copts = ["-std=c++14"],
        testonly = True,
        tags = ["manual"],
    )
