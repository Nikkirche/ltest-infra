#include <ByteOrderTest.h>
#include <CppUnit/TextTestResult.h>

#include <iostream>
#include <memory>
int main() {
  CppUnit::TextTestResult result;
  std::unique_ptr<CppUnit::Test> suite(ByteOrderTest::suite());
  suite->run(&result);
  result.print(std::cout);
  return result.wasSuccessful() ? 0 : 1;
}
