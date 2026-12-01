"""Pinned abseil build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:concurrency.bzl", "ltest_concurrency_profiles")
load("//rules:ltest.bzl", "ltest_cc_library", "ltest_gtest")
load(":concurrency.bzl", "PROFILES")

def project_targets():
    """Register this project without changing upstream workloads."""
    # Second five-project expansion; keep all upstream test bodies unchanged.

    native.cc_library(
        name = "abseil_native_library",
        srcs = ["@abseil//:sources"],
        deps = ["@abseil//:headers"],
        testonly = True,
    )

    ltest_cc_library(
        name = "abseil_library",
        srcs = ["@abseil//:sources"],
        deps = ["@abseil//:headers"],
        testonly = True,
    )

    ltest_gtest(
        name = "abseil_notification",
        srcs = ["@abseil//:absl/synchronization/notification_test.cc", "@googletest//:googletest/src/gtest_main.cc"],
        deps = [":abseil_library", "@googletest//:gtest"],
        discovery_deps = [":abseil_native_library", "@googletest//:gtest"],
        case_filter = "NotificationTest.SanityTest:NotificationTest.TracesNotify:NotificationTest.TracesWaitForNotification:NotificationTest.TracesHasBeenNotified",
        shard_count = 4,
        rounds = 1,
        tags = ["manual"],
    )

    ltest_gtest(
        name = "abseil_barrier_counter",
        srcs = ["@abseil//:absl/synchronization/barrier_test.cc", "@abseil//:absl/synchronization/blocking_counter_test.cc", "@abseil//:absl/base/call_once_test.cc", "@googletest//:googletest/src/gtest_main.cc"],
        deps = [":abseil_library", "@googletest//:gtest"],
        discovery_deps = [":abseil_native_library", "@googletest//:gtest"],
        case_filter = "Barrier.SanityTest:BlockingCounterTest.BasicFunctionality:BlockingCounterTest.TracesSignal:BlockingCounterTest.TracesWaitContinue:CallOnceTest.ExecutionCount",
        shard_count = 5,
        rounds = 1,
    )

    ltest_concurrency_profiles(PROFILES)
