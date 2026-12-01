"""Pinned oatpp build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "oatpp_base64_native_library",
        srcs = ["@oatpp//:src/oatpp/encoding/Base64.cpp", "@oatpp//:src/oatpp/Environment.cpp", "@oatpp//:src/oatpp/base/Log.cpp", "@oatpp//:src/oatpp/base/Countable.cpp", "@oatpp//:src/oatpp/data/type/Primitive.cpp", "@oatpp//:src/oatpp/data/type/Type.cpp", "@oatpp//:src/oatpp/data/share/MemoryLabel.cpp", "@oatpp//:src/oatpp/data/stream/BufferStream.cpp", "@oatpp//:src/oatpp/data/stream/Stream.cpp", "@oatpp//:src/oatpp/utils/Conversion.cpp", "@oatpp//:src/oatpp/utils/Binary.cpp", "@oatpp//:src/oatpp/utils/CRC32.cpp", "@oatpp//:src/oatpp/utils/Random.cpp", "@oatpp//:src/oatpp/utils/String.cpp", "@oatpp//:src/oatpp/utils/parser/ParsingError.cpp", "@oatpp//:src/oatpp/utils/parser/Caret.cpp", "@oatpp//:src/oatpp/async/Error.cpp", "@oatpp//:src/oatpp/async/Processor.cpp", "@oatpp//:src/oatpp/async/CoroutineWaitList.cpp", "@oatpp//:src/oatpp/async/ConditionVariable.cpp", "@oatpp//:src/oatpp/async/Lock.cpp", "@oatpp//:src/oatpp/async/Executor.cpp", "@oatpp//:src/oatpp/async/Coroutine.cpp", "@oatpp//:src/oatpp/async/worker/IOEventWorker_stub.cpp", "@oatpp//:src/oatpp/async/worker/TimerWorker.cpp", "@oatpp//:src/oatpp/async/worker/Worker.cpp", "@oatpp//:src/oatpp/async/worker/IOWorker.cpp", "@oatpp//:src/oatpp/async/worker/IOEventWorker_kqueue.cpp", "@oatpp//:src/oatpp/async/worker/IOEventWorker_common.cpp", "@oatpp//:src/oatpp/async/worker/IOEventWorker_epoll.cpp", "@oatpp//:src/oatpp/concurrency/SpinLock.cpp", "@oatpp//:src/oatpp/concurrency/Utils.cpp", "@oatpp//:src/oatpp/data/buffer/Processor.cpp", "@oatpp//:src/oatpp/data/buffer/IOBuffer.cpp", "@oatpp//:src/oatpp/data/buffer/FIFOBuffer.cpp"],
        deps = ["@oatpp//:headers", ":oatpp_native_test_engine"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        testonly = True,
    )

    ltest_cc_library(
        name = "oatpp_base64_library",
        srcs = ["@oatpp//:src/oatpp/encoding/Base64.cpp", "@oatpp//:src/oatpp/Environment.cpp", "@oatpp//:src/oatpp/base/Log.cpp", "@oatpp//:src/oatpp/base/Countable.cpp", "@oatpp//:src/oatpp/data/type/Primitive.cpp", "@oatpp//:src/oatpp/data/type/Type.cpp", "@oatpp//:src/oatpp/data/share/MemoryLabel.cpp", "@oatpp//:src/oatpp/data/stream/BufferStream.cpp", "@oatpp//:src/oatpp/data/stream/Stream.cpp", "@oatpp//:src/oatpp/utils/Conversion.cpp", "@oatpp//:src/oatpp/utils/Binary.cpp", "@oatpp//:src/oatpp/utils/CRC32.cpp", "@oatpp//:src/oatpp/utils/Random.cpp", "@oatpp//:src/oatpp/utils/String.cpp", "@oatpp//:src/oatpp/utils/parser/ParsingError.cpp", "@oatpp//:src/oatpp/utils/parser/Caret.cpp", "@oatpp//:src/oatpp/async/Error.cpp", "@oatpp//:src/oatpp/async/Processor.cpp", "@oatpp//:src/oatpp/async/CoroutineWaitList.cpp", "@oatpp//:src/oatpp/async/ConditionVariable.cpp", "@oatpp//:src/oatpp/async/Lock.cpp", "@oatpp//:src/oatpp/async/Executor.cpp", "@oatpp//:src/oatpp/async/Coroutine.cpp", "@oatpp//:src/oatpp/async/worker/IOEventWorker_stub.cpp", "@oatpp//:src/oatpp/async/worker/TimerWorker.cpp", "@oatpp//:src/oatpp/async/worker/Worker.cpp", "@oatpp//:src/oatpp/async/worker/IOWorker.cpp", "@oatpp//:src/oatpp/async/worker/IOEventWorker_kqueue.cpp", "@oatpp//:src/oatpp/async/worker/IOEventWorker_common.cpp", "@oatpp//:src/oatpp/async/worker/IOEventWorker_epoll.cpp", "@oatpp//:src/oatpp/concurrency/SpinLock.cpp", "@oatpp//:src/oatpp/concurrency/Utils.cpp", "@oatpp//:src/oatpp/data/buffer/Processor.cpp", "@oatpp//:src/oatpp/data/buffer/IOBuffer.cpp", "@oatpp//:src/oatpp/data/buffer/FIFOBuffer.cpp"],
        deps = ["@oatpp//:headers", ":oatpp_native_test_engine"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        testonly = True,
    )

    native.cc_library(
        name = "oatpp_native_test_engine",
        srcs = ["@oatpp//:src/oatpp-test/UnitTest.cpp"],
        deps = ["@oatpp//:headers"],
        testonly = True,
    )

    ltest_executable(
        name = "oatpp_base64",
        srcs = ["@oatpp//:test/oatpp/encoding/Base64Test.cpp", "//projects/oatpp:adapters/oatpp_base64.cpp"],
        deps = ["@oatpp//:headers", ":oatpp_native_test_engine", ":oatpp_base64_library"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "oatpp_base64_native",
        srcs = ["@oatpp//:test/oatpp/encoding/Base64Test.cpp", "//projects/oatpp:adapters/oatpp_base64.cpp"],
        deps = ["@oatpp//:headers", ":oatpp_native_test_engine", ":oatpp_base64_native_library"],
        testonly = True,
        tags = ["manual"],
    )
