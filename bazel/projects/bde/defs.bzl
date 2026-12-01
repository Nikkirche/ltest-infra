"""Pinned bde build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "bde_bsllock_reporter",
        srcs = ["@bde//:groups/bsl/bsls/bsls_bsltestutil.cpp", "@bde//:groups/bsl/bsls/bsls_buildtarget.cpp", "@bde//:groups/bsl/bsls/bsls_assertimputil.cpp", "@bde//:groups/bsl/bsls/bsls_libraryfeatures.cpp"],
        deps = ["@bde//:headers"],
        testonly = True,
    )

    ltest_executable(
        name = "bde_bsllock",
        srcs = ["@bde//:groups/bsl/bsls/bsls_bsllock.t.cpp"],
        deps = ["@bde//:headers", ":bde_bsllock_reporter"],
        rounds = 1,
        framework = "executable",
        app_args = ["2"],
    )

    native.cc_binary(
        name = "bde_bsllock_native",
        srcs = ["@bde//:groups/bsl/bsls/bsls_bsllock.t.cpp"],
        deps = ["@bde//:headers", ":bde_bsllock_reporter"],
        testonly = True,
        tags = ["manual"],
    )
