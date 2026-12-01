#define main hiredis_full_test_main
#include <test.c>
#undef main
__attribute__((visibility("default"))) int main(void) {
  test_format_commands();
  test_reply_reader();
  printf("Completed original Hiredis helpers: %d tests, %d failures\n", tests,
         fails);
  return fails ? 1 : 0;
}
