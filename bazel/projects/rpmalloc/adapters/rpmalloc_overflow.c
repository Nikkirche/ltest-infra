#define main rpmalloc_full_test_main
#include <test/main.c>
#undef main
__attribute__((visibility("default"))) int main(void) {
  return test_mul_overflow();
}
