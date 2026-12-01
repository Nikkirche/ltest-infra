"""Pinned libevent build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "libevent_minheap_native_library",
        srcs = ["@libevent//:event.c", "@libevent//:evutil.c", "@libevent//:evutil_rand.c", "@libevent//:log.c", "@libevent//:evthread.c", "@libevent//:signal.c", "@libevent//:epoll.c", "@libevent//:poll.c", "@libevent//:select.c", "@libevent//:evmap.c", "@libevent//:evutil_time.c", "@libevent//:signalfd.c", "@libevent//:strlcpy.c"],
        deps = ["@libevent//:headers", ":libevent_tinytest"],
        copts = [],
        testonly = True,
    )

    ltest_cc_library(
        name = "libevent_minheap_library",
        srcs = ["@libevent//:event.c", "@libevent//:evutil.c", "@libevent//:evutil_rand.c", "@libevent//:log.c", "@libevent//:evthread.c", "@libevent//:signal.c", "@libevent//:epoll.c", "@libevent//:poll.c", "@libevent//:select.c", "@libevent//:evmap.c", "@libevent//:evutil_time.c", "@libevent//:signalfd.c", "@libevent//:strlcpy.c"],
        deps = ["@libevent//:headers", ":libevent_tinytest"],
        copts = [],
        testonly = True,
    )

    native.cc_library(
        name = "libevent_tinytest",
        srcs = ["@libevent//:test/tinytest.c"],
        deps = ["@libevent//:headers"],
        testonly = True,
    )

    ltest_executable(
        name = "libevent_minheap",
        srcs = ["@libevent//:test/regress_minheap.c", "//projects/libevent:adapters/libevent_minheap.c"],
        deps = ["@libevent//:headers", ":libevent_tinytest", ":libevent_minheap_library"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "libevent_minheap_native",
        srcs = ["@libevent//:test/regress_minheap.c", "//projects/libevent:adapters/libevent_minheap.c"],
        deps = ["@libevent//:headers", ":libevent_tinytest", ":libevent_minheap_native_library"],
        testonly = True,
        tags = ["manual"],
    )
