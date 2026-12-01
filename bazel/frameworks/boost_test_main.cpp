// Instrument the entry point and consumer tests; keep the framework native.
#include <boost/test/unit_test.hpp>

boost::unit_test::test_suite* init_unit_test_suite(int, char**);

int main(int argc, char** argv) {
  return boost::unit_test::unit_test_main(&init_unit_test_suite, argc, argv);
}
