#include <oatpp/Environment.hpp>
#include <oatpp/encoding/Base64Test.hpp>
int main() {
  oatpp::Environment::init();
  {
    oatpp::test::encoding::Base64Test test;
    test.run();
  }
  oatpp::Environment::destroy();
  return 0;
}
