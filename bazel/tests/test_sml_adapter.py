"""Check failure propagation and selection in the deferred SML test harness."""
import pathlib
import subprocess
import tempfile
import unittest


class SmlAdapterTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp = tempfile.TemporaryDirectory()
        root = pathlib.Path(__file__).resolve().parents[1]
        source = pathlib.Path(cls.temp.name) / "control.cpp"
        source.write_text(r'''
#include "sml_test.hpp"
#include <cstring>
int ltest_boost_sml_main(int, char**);
static const char* mode;
static void callback() {
  LTestSmlExpect(std::strcmp(mode, "failure") != 0, "control", __FILE__, __LINE__);
  LTestSmlExpect(true, "control", __FILE__, __LINE__);
  if (std::strcmp(mode, "missing_assertion") != 0)
    LTestSmlExpect(true, "control", __FILE__, __LINE__);
}
int main(int argc, char** argv) {
  mode = argv[1];
  LTestSmlRegister(callback);
  LTestSmlRegister(callback);
  if (std::strcmp(mode, "missing_callback") != 0) LTestSmlRegister(callback);
  char name[] = "process_the_same_event";
  char* selected[] = {argv[0], name};
  return ltest_boost_sml_main(2, selected);
}
''')
        cls.binary = pathlib.Path(cls.temp.name) / "control"
        subprocess.run([
            "clang++-19", "-std=c++20", "-UNDEBUG", "-I",
            str(root / "projects/boost_sml/adapters"), str(source),
            str(root / "projects/boost_sml/adapters/sml_engine.cpp"),
            "-o", str(cls.binary),
        ], check=True)

    @classmethod
    def tearDownClass(cls):
        cls.temp.cleanup()

    def test_success(self):
        result = subprocess.run([self.binary, "success"], capture_output=True,
                                text=True)
        self.assertEqual(result.returncode, 0)
        self.assertEqual(result.stdout,
                         "process_the_same_event: 3 assertions passed\n")

    def test_assertion_failure(self):
        self.assertEqual(subprocess.run([self.binary, "failure"],
                         capture_output=True).returncode, 1)

    def test_missing_assertion(self):
        self.assertEqual(subprocess.run([self.binary, "missing_assertion"],
                         capture_output=True).returncode, 2)

    def test_missing_callback(self):
        self.assertEqual(subprocess.run([self.binary, "missing_callback"],
                         capture_output=True).returncode, 2)


if __name__ == "__main__":
    unittest.main()
