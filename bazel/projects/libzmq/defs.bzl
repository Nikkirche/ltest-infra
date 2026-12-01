"""Pinned libzmq build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "libzmq_atomic_counter_native_library",
        srcs = ["@libzmq//:src/zmq_utils.cpp", "@libzmq//:src/err.cpp", "@libzmq//:src/clock.cpp", "@libzmq//:src/thread.cpp"],
        deps = ["@libzmq//:headers", ":libzmq_unity_engine"],
        copts = ["-fvisibility=hidden"],
        testonly = True,
    )

    ltest_cc_library(
        name = "libzmq_atomic_counter_library",
        srcs = ["@libzmq//:src/zmq_utils.cpp", "@libzmq//:src/err.cpp", "@libzmq//:src/clock.cpp", "@libzmq//:src/thread.cpp"],
        deps = ["@libzmq//:headers", ":libzmq_unity_engine"],
        copts = ["-fvisibility=hidden"],
        testonly = True,
    )

    native.cc_library(
        name = "libzmq_unity_engine",
        srcs = ["@libzmq//:external/unity/unity.c"],
        deps = ["@libzmq//:headers"],
        testonly = True,
    )

    ltest_executable(
        name = "libzmq_atomic_counter",
        srcs = ["@libzmq//:tests/test_atomics.cpp"],
        deps = ["@libzmq//:headers", ":libzmq_unity_engine", ":libzmq_atomic_counter_library"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "libzmq_atomic_counter_native",
        srcs = ["@libzmq//:tests/test_atomics.cpp"],
        deps = ["@libzmq//:headers", ":libzmq_unity_engine", ":libzmq_atomic_counter_native_library"],
        testonly = True,
        tags = ["manual"],
    )
