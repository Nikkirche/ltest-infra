"""Pinned concurrency_kit build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_executable", "ltest_prebuilt_suite")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "concurrency_kit_ring_spsc",
        srcs = ["@concurrency_kit//:regressions/ck_ring/validate/ck_ring_spsc.c", "@concurrency_kit//:src/ck_barrier_centralized.c"],
        deps = ["@concurrency_kit//:headers"],
        app_args = ["2", "0", "8"],
        rounds = 20,
        strategies = [],
    )

    native.cc_binary(
        name = "concurrency_kit_ring_spsc_native",
        srcs = ["@concurrency_kit//:regressions/ck_ring/validate/ck_ring_spsc.c", "@concurrency_kit//:src/ck_barrier_centralized.c"],
        deps = ["@concurrency_kit//:headers"],
        testonly = True,
        tags = ["manual"],
    )

    ltest_prebuilt_suite(
        name = "concurrency_kit_ring_spsc_probe",
        binary = ":concurrency_kit_ring_spsc_instrumented",
        discovery = ":concurrency_kit_ring_spsc_native",
        framework = "executable",
        app_args = ["2", "0", "8"],
        rounds = 20,
        tags = ["manual"],
    )

    ltest_concurrency_profiles(PROFILES)
