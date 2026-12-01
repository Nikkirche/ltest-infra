"""Pinned jthread build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable", "ltest_prebuilt_suite")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""

    # This pre-standard implementation intentionally defines std::jthread and
    # std::stop_token itself. Compile its original consumers in C++17 mode.
    [
        ltest_cc_library(
            name = "jthread_" + suite + "_objects",
            srcs = ["@jthread//:source/test_" + suite + ".cpp"],
            deps = ["@jthread//:headers"],
            copts = ["-std=c++17"],
            alwayslink = True,
            testonly = True,
            tags = ["manual"] if suite in ["jthread1", "jthread2"] else [],
        )
        for suite in ["stoken", "stopcb", "jthread1", "jthread2", "cvcb"]
    ]

    [
        ltest_executable(
            name = "jthread_" + suite,
            srcs = [],
            deps = [":jthread_" + suite + "_objects"],
            rounds = 20 if suite in ["stoken", "stopcb", "cvcb"] else 1,
            strategies = [] if suite == "cvcb" else ["pct"],
            tags = ["manual"] if suite in ["jthread1", "jthread2"] else [],
        )
        for suite in ["stoken", "stopcb", "jthread1", "jthread2", "cvcb"]
    ]

    native.cc_binary(
        name = "jthread_jthread1_native",
        srcs = ["@jthread//:source/test_jthread1.cpp"],
        deps = ["@jthread//:headers"],
        copts = ["-std=c++17"],
        testonly = True,
        tags = ["manual"],
    )

    native.cc_binary(
        name = "jthread_jthread2_native",
        srcs = ["@jthread//:source/test_jthread2.cpp"],
        deps = ["@jthread//:headers"],
        copts = ["-std=c++17"],
        testonly = True,
        tags = ["manual"],
    )

    native.cc_binary(
        name = "jthread_cvcb_native",
        srcs = ["@jthread//:source/test_cvcb.cpp"],
        deps = ["@jthread//:headers"],
        copts = ["-std=c++17"],
        testonly = True,
        tags = ["manual"],
    )

    ltest_prebuilt_suite(
        name = "jthread_cvcb_probe",
        binary = ":jthread_cvcb_instrumented",
        discovery = ":jthread_cvcb_instrumented",
        framework = "executable",
        rounds = 20,
        tags = ["manual"],
    )

    ltest_concurrency_profiles(PROFILES)
