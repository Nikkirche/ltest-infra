"""Pinned diligent_core build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_gtest")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "diligent_thread_signals_reporter",
        srcs = ["@diligent_core//:Primitives/src/DebugOutput.cpp", "@diligent_core//:Platforms/Basic/src/BasicPlatformDebug.cpp", "@diligent_core//:Platforms/Linux/src/LinuxDebug.cpp", "@diligent_core//:Platforms/Basic/src/BasicFileSystem.cpp"],
        deps = ["@diligent_core//:headers"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        linkopts = ["-Wl,--gc-sections"],
        testonly = True,
    )

    ltest_gtest(
        name = "diligent_thread_signals",
        srcs = ["@diligent_core//:Tests/DiligentCoreTest/src/Common/ThreadSignalTest.cpp", "@googletest//:googletest/src/gtest_main.cc"],
        deps = ["@diligent_core//:headers", ":diligent_thread_signals_reporter", "@googletest//:gmock"],
        discovery_deps = ["@diligent_core//:headers", ":diligent_thread_signals_reporter", "@googletest//:gmock"],
        case_filter = "Common_Threading.TickSignal_WaitsForNextTickWhenArmed:Common_Threading.TickSignal_NoLostWakeupIfTickHappensBeforeWait:Common_Threading.TickSignal_CoalescesMultipleTicksToLatestValue:Common_Threading.TickSignal_WaitNextUpdatesSeenEpochSoSecondWaitBlocksUntilNextTick",
        rounds = 20,
        shard_count = 2,
    )
