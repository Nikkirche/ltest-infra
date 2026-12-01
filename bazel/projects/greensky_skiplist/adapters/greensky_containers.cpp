// Retain the original helpers and their failure returns. The upstream summary
// main returns zero even after a failed helper, so propagate those returns
// here.
#define main greensky_summary_main
#include <tests/container_test.cc>
#undef main

int main() {
  for (auto test : {map_basic_wait, map_basic_gc, map_self_refer_test,
                    set_basic_wait, set_basic_gc, set_self_refer_test}) {
    if (test() != 0) {
      return EXIT_FAILURE;
    }
  }
  puts("Completed six original skiplist container helpers");
  return EXIT_SUCCESS;
}
