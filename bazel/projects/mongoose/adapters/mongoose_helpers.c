#define main mongoose_full_unit_main
#include <test/unit_test.c>
#undef main
__attribute__((visibility("default"))) int main(void) {
  test_match();
  test_http_get_var();
  test_url();
  test_base64();
  test_iobuf();
  test_str();
  printf("Completed six original Mongoose helpers: %d assertions\n",
         s_num_tests);
  return s_error ? 1 : 0;
}
