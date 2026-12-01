#define main gflags_full_unit_main
#include <test/gflags_unittest.cc>
#undef main
__attribute__((visibility("default"))) int main() {
  GFLAGS_NAMESPACE::Test_SetFlagValueTest_OrdinaryValues::Run();
  GFLAGS_NAMESPACE::Test_FlagSaverTest_CanSaveStringFlagStates::Run();
  GFLAGS_NAMESPACE::Test_FlagSaverTest_CanSaveVariousTypedFlagValues::Run();
  puts("Completed three original gflags value/state helpers");
  return 0;
}
