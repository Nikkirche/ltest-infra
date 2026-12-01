"""Pinned uwebsockets build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "uwebsockets_topics",
        srcs = ["@uwebsockets//:tests/TopicTree.cpp"],
        deps = ["@uwebsockets//:headers"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "uwebsockets_topics_native",
        srcs = ["@uwebsockets//:tests/TopicTree.cpp"],
        deps = ["@uwebsockets//:headers"],
        testonly = True,
        tags = ["manual"],
    )
