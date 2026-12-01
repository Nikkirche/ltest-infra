// Expose unchanged RE2 test registrations through the native GoogleTest engine.
#include <gtest/gtest.h>

#include <string>

namespace {
class Re2Test : public testing::Test {
 public:
  explicit Re2Test(void (*body)()) : body_(body) {}

 private:
  void TestBody() override { body_(); }
  void (*body_)();
};
}  // namespace

void RegisterTest(void (*body)(), const char* name) {
  const std::string full_name(name);
  const auto dot = full_name.find('.');
  const auto suite = full_name.substr(0, dot);
  const auto test = full_name.substr(dot + 1);
  testing::RegisterTest(suite.c_str(), test.c_str(), nullptr, nullptr, __FILE__,
                        __LINE__, [body]() { return new Re2Test(body); });
}
