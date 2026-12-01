#include <unittest/public_func.c>
__attribute__((visibility("default"))) int main(void) {
  Suite *suite = suite_create("Original CivetWeb helpers");
  TCase *cases = tcase_create("Functional API");
  tcase_add_test(cases, test_mg_get_builtin_mime_type);
  tcase_add_test(cases, test_mg_strncasecmp);
  tcase_add_test(cases, test_mg_get_var);
  tcase_add_test(cases, test_mg_url_encode);
  tcase_add_test(cases, test_mg_url_decode);
  suite_add_tcase(suite, cases);
  SRunner *runner = srunner_create(suite);
  srunner_set_fork_status(runner, CK_NOFORK);
  srunner_run_all(runner, CK_NORMAL);
  int failed = srunner_ntests_failed(runner);
  srunner_free(runner);
  return failed ? 1 : 0;
}
