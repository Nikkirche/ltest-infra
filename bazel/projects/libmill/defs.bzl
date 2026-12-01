"""Pinned libmill build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "libmill_coroutine_storage_native_library",
        srcs = ["@libmill//:chan.c", "@libmill//:cr.c", "@libmill//:debug.c", "@libmill//:ip.c", "@libmill//:list.c", "@libmill//:mfork.c", "@libmill//:poller.c", "@libmill//:slist.c", "@libmill//:stack.c", "@libmill//:tcp.c", "@libmill//:timer.c", "@libmill//:udp.c", "@libmill//:unix.c", "@libmill//:dns/dns.c", "@libmill//:file.c", "@libmill//:ssl.c"],
        deps = ["@libmill//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "libmill_coroutine_storage_library",
        srcs = ["@libmill//:chan.c", "@libmill//:cr.c", "@libmill//:debug.c", "@libmill//:ip.c", "@libmill//:list.c", "@libmill//:mfork.c", "@libmill//:poller.c", "@libmill//:slist.c", "@libmill//:stack.c", "@libmill//:tcp.c", "@libmill//:timer.c", "@libmill//:udp.c", "@libmill//:unix.c", "@libmill//:dns/dns.c", "@libmill//:file.c", "@libmill//:ssl.c"],
        deps = ["@libmill//:headers"],
        copts = [],
        testonly = True,
    )

    ltest_executable(
        name = "libmill_coroutine_storage",
        srcs = ["@libmill//:tests/cls.c"],
        deps = ["@libmill//:headers", ":libmill_coroutine_storage_library"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "libmill_coroutine_storage_native",
        srcs = ["@libmill//:tests/cls.c"],
        deps = ["@libmill//:headers", ":libmill_coroutine_storage_native_library"],
        testonly = True,
        tags = ["manual"],
    )
