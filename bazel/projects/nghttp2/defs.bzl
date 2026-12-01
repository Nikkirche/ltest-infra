"""Pinned nghttp2 build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    ltest_executable(
        name = "nghttp2_base64",
        srcs = ["@nghttp2//:src/base64_test.cc", "//projects/nghttp2:adapters/nghttp2_base64.cpp"],
        deps = ["@nghttp2//:headers", "@ng_munit//:engine"],
        rounds = 1,
        framework = "executable",
        app_args = ["--no-fork", "--seed", "1729"],
    )

    native.cc_binary(
        name = "nghttp2_base64_native",
        srcs = ["@nghttp2//:src/base64_test.cc", "//projects/nghttp2:adapters/nghttp2_base64.cpp"],
        deps = ["@nghttp2//:headers", "@ng_munit//:engine"],
        testonly = True,
        tags = ["manual"],
    )
