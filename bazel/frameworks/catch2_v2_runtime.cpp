// Keep the vendored Catch2 v2 implementation outside LTest instrumentation.
#define CATCH_CONFIG_RUNNER
#include <catch2/catch.hpp>

extern "C" int ltest_catch2_v2_run(int argc, char** argv) {
  return Catch::Session().run(argc, argv);
}
