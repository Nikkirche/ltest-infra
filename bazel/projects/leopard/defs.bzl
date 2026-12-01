"""Pinned leopard build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "leopard_parallel_accumulate",
        srcs = ["@leopard//:test/par_accumulate_tester.cc"],
        deps = ["@leopard//:headers"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "leopard_parallel_accumulate_native",
        srcs = ["@leopard//:test/par_accumulate_tester.cc"],
        deps = ["@leopard//:headers"],
        testonly = True,
        tags = ["manual"],
    )
