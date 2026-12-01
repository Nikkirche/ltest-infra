#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>

#include "sml_test.hpp"

namespace {
std::vector<void (*)()> &Callbacks() {
  static std::vector<void (*)()> callbacks;
  return callbacks;
}

unsigned assertions = 0;
} // namespace

void LTestSmlRegister(void (*callback)()) { Callbacks().push_back(callback); }

void LTestSmlExpect(bool result, const char *expression, const char *file,
                    int line) {
  ++assertions;
  if (!result) {
    std::fprintf(stderr, "%s:%d:%s\n", file, line, expression);
    std::exit(1);
  }
}

int ltest_boost_sml_main(int argc, char **argv) {
  if (argc != 2 || Callbacks().size() != 3) {
    return 2;
  }
  const bool same_event = std::strcmp(argv[1], "process_the_same_event") == 0;
  const bool multiple_threads =
      std::strcmp(argv[1], "process_from_multiple_threads") == 0;
  if (!same_event && !multiple_threads) {
    return 2;
  }
  assertions = 0;
  Callbacks()[same_event ? 0 : 1]();
  const unsigned expected = same_event ? 3 : 1;
  if (assertions != expected) {
    return 2;
  }
  std::printf("%s: %u assertions passed\n", argv[1], expected);
  return 0;
}
