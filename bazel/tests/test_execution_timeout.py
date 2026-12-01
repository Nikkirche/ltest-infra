"""A timed-out attempt must publish infra artifacts and kill its forked child."""

import importlib.util
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch
import xml.etree.ElementTree as ET

spec = importlib.util.spec_from_file_location(
    'timeout_runner', Path(__file__).parents[1] / 'ltest_runner.py')
runner = importlib.util.module_from_spec(spec)
spec.loader.exec_module(runner)


class ExecutionTimeoutTest(unittest.TestCase):
    def test_fresh_child_is_terminated_and_timeout_is_infrastructure(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            source = root / 'waiting.c'
            source.write_text('''
#include <stdio.h>
#include <unistd.h>
int main(int argc, char **argv) {
  pid_t child = fork();
  if (child == 0) { for (;;) pause(); }
  FILE *file = fopen(argv[argc - 1], "w");
  fprintf(file, "%d", child);
  fclose(file);
  for (;;) pause();
}
''')
            binary, preload = root / 'waiting', root / 'empty.so'
            subprocess.run(['clang-19', str(source), '-o', str(binary)], check=True)
            subprocess.run(['clang-19', '-shared', '-fPIC', '-x', 'c', '-',
                            '-o', str(preload)], input=b'void unused(void) {}', check=True)
            child_file = root / 'child.pid'
            environment = dict(
                TEST_UNDECLARED_OUTPUTS_DIR=str(root / 'outputs'),
                XML_OUTPUT_FILE=str(root / 'test.xml'),
                TEST_INFRASTRUCTURE_FAILURE_FILE=str(root / 'infra'),
                TEST_SHARD_INDEX='0', TEST_TOTAL_SHARDS='1', TEST_RANDOM_SEED='1')
            with patch.dict(os.environ, environment), patch.object(sys, 'argv', [
                'runner', str(binary), str(binary), str(preload),
                '--framework=executable', '--strategy=pct', '--rounds=1',
                '--execution-timeout=1', '--app-arg=' + str(child_file),
            ]):
                result = runner.main()
            self.assertEqual(result, 2)
            report = ET.parse(root / 'test.xml').getroot()
            self.assertEqual(report.get('errors'), '1')
            self.assertEqual(report.get('failures'), '0')
            self.assertTrue((root / 'infra').exists())
            manifest = json.loads((root / 'outputs/manifest.json').read_text())
            self.assertEqual(manifest['cases'][0]['exit_code'], 124)
            child = Path('/proc') / child_file.read_text().strip() / 'stat'
            if child.exists():
                self.assertEqual(child.read_text().split(') ', 1)[1][0], 'Z')


if __name__ == '__main__':
    unittest.main()
