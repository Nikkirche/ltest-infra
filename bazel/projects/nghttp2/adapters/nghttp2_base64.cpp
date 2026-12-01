#include <base64_test.h>
int main(int argc, char **argv) {
  return munit_suite_main(&nghttp2::base64_suite, nullptr, argc, argv);
}
