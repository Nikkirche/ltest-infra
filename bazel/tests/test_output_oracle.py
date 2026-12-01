import argparse
import importlib.util
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location(
    "oracle_runner", Path(__file__).parents[1] / "ltest_runner.py")
runner = importlib.util.module_from_spec(spec)
spec.loader.exec_module(runner)


class OutputOracleTest(unittest.TestCase):
    def test_each_round_preserves_raw_output_and_runs_native_oracle(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            log = root / "case.log"
            log.write_bytes(b"scheduler\n" + runner.OUTPUT_BEGIN + b"one\xff\n" +
                            runner.OUTPUT_END + runner.OUTPUT_BEGIN + b"two\n" +
                            runner.OUTPUT_END + b"success!\n")
            args = argparse.Namespace(rounds=2, oracle="oracle",
                                      output_reference="golden", oracle_arg=[])
            with patch.object(runner.subprocess, "run", return_value=
                              subprocess.CompletedProcess([], 0)) as execute:
                status, records = runner.check_output_oracle(args, log, root, 1)
            self.assertEqual(status, 0)
            self.assertEqual(len(records), 2)
            self.assertEqual(execute.call_count, 2)
            self.assertEqual((root / records[0]["stdout"]).read_bytes(), b"one\xff\n")
            self.assertEqual((root / records[1]["stdout"]).read_bytes(), b"two\n")

    def test_mismatch_and_comparator_crash_have_different_classifications(self):
        for native_code, expected in [(1, 1), (2, 2), (-11, 2), (77, 77)]:
            with self.subTest(code=native_code), tempfile.TemporaryDirectory() as directory:
                root = Path(directory)
                log = root / "case.log"
                log.write_bytes(runner.OUTPUT_BEGIN + b"wrong\n" + runner.OUTPUT_END)
                args = argparse.Namespace(rounds=1, oracle="oracle",
                                          output_reference="golden", oracle_arg=[])
                with patch.object(runner.subprocess, "run", return_value=
                                  subprocess.CompletedProcess([], native_code)):
                    status, records = runner.check_output_oracle(args, log, root, 1)
                self.assertEqual(status, expected)
                self.assertEqual(records[0]["exit_code"], native_code)

    def test_missing_completed_round_is_infrastructure_failure(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            log = root / "case.log"
            log.write_bytes(runner.OUTPUT_BEGIN + b"incomplete")
            args = argparse.Namespace(rounds=1)
            with self.assertRaisesRegex(RuntimeError, "missed a completed execution"):
                runner.check_output_oracle(args, log, root, 1)
