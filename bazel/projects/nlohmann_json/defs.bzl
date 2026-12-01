"""Pinned nlohmann_json build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_doctest")

def project_targets():
    """Register this project without changing upstream workloads."""

    # Third five-project expansion: unchanged upstream tests.
    native.cc_library(
        name = "nlohmann_doctest_runtime",
        srcs = ["//projects/nlohmann_json:adapters/nlohmann_doctest_runtime.cpp"],
        deps = ["@nlohmann_json//:headers"],
        copts = ["-Dmain=ltest_doctest_main"],
        testonly = True,
    )

    ltest_doctest(
        name = "nlohmann_file_input",
        srcs = ["frameworks/doctest_main.cpp", "@nlohmann_json//:tests/src/unit-file_input.cpp"],
        deps = [":nlohmann_doctest_runtime", "@nlohmann_json//:headers"],
        rounds = 1,
    )
