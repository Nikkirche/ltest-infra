#include <picotest.h>
void test_lib__common__time_c(void);
int main(void) {
  subtest("time", test_lib__common__time_c);
  return done_testing();
}
