#pragma once

void LTestSmlRegister(void (*callback)());
void LTestSmlExpect(bool result, const char* expression, const char* file,
                    int line);

#define expect(...) \
  LTestSmlExpect(bool(__VA_ARGS__), #__VA_ARGS__, __FILE__, __LINE__)
#define static_expect(...) static_assert((__VA_ARGS__), "fail")

struct test {
  template <class Callback>
  test(Callback callback) {
    LTestSmlRegister(+callback);
  }
};
