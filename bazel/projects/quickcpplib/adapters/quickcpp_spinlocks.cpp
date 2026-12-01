// Load declarations before QuickCppLib requests Catch's implementation.
// The include guard keeps the existing Catch2 v2 engine native.
#define CATCH_CONFIG_PREFIX_ALL
#include <catch2/catch.hpp>
#include <cstring>
#include <test/spinlock_tribool.cpp>
