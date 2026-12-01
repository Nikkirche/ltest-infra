#define main libhv_base64_cli_main
#include <unittest/base64_test.c>
#undef main
int main(void) {
  test();
  puts("Completed original libhv base64 assertions");
  return 0;
}
