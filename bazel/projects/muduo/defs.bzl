"""Pinned muduo build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_cc_library(
        name = "muduo_base_library",
        srcs = ["@muduo//:sources"],
        deps = ["@muduo//:headers"],
        testonly = True,
    )

    [
        ltest_executable(
            name = "muduo_" + suite,
            srcs = ["@muduo//:muduo/base/tests/" + source + "_test.cc"],
            deps = [":muduo_base_library"],
            rounds = 20,
        )
        for suite, source in [
            ("blocking_queue", "BlockingQueue"),
            ("bounded_queue", "BoundedBlockingQueue"),
        ]
    ]
