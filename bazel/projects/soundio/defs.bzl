"""Pinned soundio build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "soundio_ring_buffer_native_library",
        srcs = [
            "@soundio//:src/soundio.c",
            "@soundio//:src/util.c",
            "@soundio//:src/os.c",
            "@soundio//:src/dummy.c",
            "@soundio//:src/channel_layout.c",
            "@soundio//:src/ring_buffer.c",
        ],
        deps = ["@soundio//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "soundio_ring_buffer_library",
        srcs = [
            "@soundio//:src/soundio.c",
            "@soundio//:src/util.c",
            "@soundio//:src/os.c",
            "@soundio//:src/dummy.c",
            "@soundio//:src/channel_layout.c",
            "@soundio//:src/ring_buffer.c",
        ],
        deps = ["@soundio//:headers"],
        testonly = True,
    )

    ltest_executable(
        name = "soundio_ring_buffer",
        srcs = ["@soundio//:test/unit_tests.c"],
        deps = ["@soundio//:headers", ":soundio_ring_buffer_library"],
        rounds = 1,
        app_args = ["ring buffer basic"],
    )

    native.cc_binary(
        name = "soundio_ring_buffer_native",
        srcs = ["@soundio//:test/unit_tests.c"],
        deps = ["@soundio//:headers", ":soundio_ring_buffer_native_library"],
        testonly = True,
        tags = ["manual"],
    )

    ltest_concurrency_profiles(PROFILES)
