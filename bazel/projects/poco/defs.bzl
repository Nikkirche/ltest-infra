"""Pinned poco build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//rules:ltest.bzl", "ltest_executable")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "poco_cppunit_engine",
        srcs = ["@poco//:CppUnit/src/TestResult.cpp", "@poco//:CppUnit/src/TestFailure.cpp", "@poco//:CppUnit/src/CppUnitException.cpp", "@poco//:CppUnit/src/TextTestResult.cpp", "@poco//:CppUnit/src/TestDecorator.cpp", "@poco//:CppUnit/src/TestSuite.cpp", "@poco//:CppUnit/src/TestCase.cpp"],
        deps = ["@poco//:headers"],
        testonly = True,
    )

    ltest_executable(
        name = "poco_byte_order",
        srcs = ["@poco//:Foundation/testsuite/src/ByteOrderTest.cpp", "//projects/poco:adapters/poco_byte_order.cpp"],
        deps = ["@poco//:headers", ":poco_cppunit_engine"],
        rounds = 1,
        framework = "executable",
        app_args = [],
    )

    native.cc_binary(
        name = "poco_byte_order_native",
        srcs = ["@poco//:Foundation/testsuite/src/ByteOrderTest.cpp", "//projects/poco:adapters/poco_byte_order.cpp"],
        deps = ["@poco//:headers", ":poco_cppunit_engine"],
        testonly = True,
        tags = ["manual"],
    )
