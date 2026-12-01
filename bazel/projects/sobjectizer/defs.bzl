"""Pinned sobjectizer build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "sobjectizer_mpsc_locks",
        srcs = ["@sobjectizer//:dev/test/so_5/mpsc_queue_traits/locks/main.cpp", "@sobjectizer//:dev/so_5/disp/mpsc_queue_traits/pub.cpp"],
        deps = ["@sobjectizer//:headers"],
        rounds = 1,
    )

    native.cc_binary(
        name = "sobjectizer_mpsc_locks_native",
        srcs = ["@sobjectizer//:dev/test/so_5/mpsc_queue_traits/locks/main.cpp", "@sobjectizer//:dev/so_5/disp/mpsc_queue_traits/pub.cpp"],
        deps = ["@sobjectizer//:headers"],
        testonly = True,
        tags = ["manual"],
    )
