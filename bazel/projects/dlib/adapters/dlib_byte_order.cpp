#include <dlib/test/tester.h>

#include <iostream>
int main() {
  try {
    test::testers().at("test_byte_orderer")->perform_test();
    std::cout << "Completed original byte_orderer checks: "
              << test::number_of_testing_statements_executed() << "\n";
    return 0;
  } catch (const std::exception &error) {
    std::cerr << error.what() << "\n";
    return 1;
  }
}
