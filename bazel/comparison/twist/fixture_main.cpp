#include <wheels/test/fail.hpp>
#include <wheels/test/register.hpp>

#include <cstdio>
#include <cstdlib>
#include <string_view>
#include <utility>
#include <vector>

namespace {

auto& Tests() {
  static std::vector<wheels::test::ITestPtr> tests;
  return tests;
}

}  // namespace

namespace wheels::test {

void RegisterTest(ITestPtr test) {
  Tests().push_back(std::move(test));
}

void FailTest(const std::string& reason) {
  std::fprintf(stderr, "Twist fixture assertion: %s\n", reason.c_str());
  std::abort();
}

}  // namespace wheels::test

int main(int argc, char** argv) {
  bool list = argc == 2 && std::string_view(argv[1]) == "--list";
  for (const auto& test : Tests()) {
    if (test->Options().IsEnabled() && !test->Options().force_fork_) {
      if (list) {
        std::printf("%s.%s\n", test->Suite().c_str(), test->Name().c_str());
      } else if (argc == 3 && test->Suite() == argv[1] && test->Name() == argv[2]) {
        test->Run();
        return 0;
      }
    }
  }
  if (!list) {
    std::fputs("No matching Twist fixture\n", stderr);
  }
  return list ? 0 : 2;
}
