// Compile Taskflow's exact vendored framework engine without instrumentation.
#define DOCTEST_CONFIG_IMPLEMENT_WITH_MAIN
#define main ltest_doctest_main
#include <doctest.h>
