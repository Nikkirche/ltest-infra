"""Exercise the generated entry point and real exec argument forwarding."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest


RULES = Path(__file__).resolve().parents[1] / 'rules'


class LauncherTest(unittest.TestCase):
    def invoke(self, oracle, expected_failure=0, completion_marker=''):
        with tempfile.TemporaryDirectory(prefix="ltest runfiles ' ") as directory:
            root = Path(directory) / '_main'
            root.mkdir()
            shutil.copyfile(RULES / 'launch.py', root / 'launch.py')
            (root / 'runner.py').write_text(
                'import json, sys\nprint(json.dumps(sys.argv[1:]))\nsys.exit(23)\n')
            literal = "spaces ; ]=] ' \" $HOME $(touch SHOULD_NOT_EXIST) `false` \\ \n λ"
            config = dict(runner='runner.py', binary='a binary', discovery='native binary',
                          preload='../sdk/preload.so', framework='gtest', strategy='pct',
                          case_filter=literal,
                          app_args=[dict(literal=literal), dict(literal=''),
                                    dict(runfile='input with spaces')],
                          oracle='oracle binary' if oracle else None,
                          output_reference='golden output', oracle_args=[literal, ''])
            if expected_failure:
                config['expected_failure'] = expected_failure
            if completion_marker:
                config['completion_marker'] = completion_marker
            (root / 'config.json').write_text(json.dumps(config))
            template = (RULES / 'launch.py.tpl').read_text()
            (root / 'entry.py').write_text(template.replace('@LAUNCHER@', '"launch.py"')
                                          .replace('@CONFIG@', '"config.json"'))
            result = subprocess.run(
                [sys.executable, str(root / 'entry.py'), '--seed=1730', '--rounds=1'],
                env=dict(os.environ, TEST_SRCDIR=str(root.parent), TEST_WORKSPACE='_main'),
                cwd=root, capture_output=True, text=True)
            self.assertEqual(result.returncode, 23, result.stderr)
            expected = [str(root / 'a binary'), str(root / 'native binary'),
                        str(root / '../sdk/preload.so'), '--framework=gtest', '--strategy=pct',
                        '--case-filter=' + literal, '--app-arg=' + literal, '--app-arg=',
                        '--app-arg=' + str(root / 'input with spaces')]
            if expected_failure:
                expected += ['--expected-failure=' + str(expected_failure)]
            if completion_marker:
                expected += ['--completion-marker=' + completion_marker]
            if oracle:
                expected += ['--oracle=' + str(root / 'oracle binary'),
                             '--output-reference=' + str(root / 'golden output'),
                             '--oracle-arg=' + literal, '--oracle-arg=']
            self.assertEqual(json.loads(result.stdout), expected + ['--seed=1730', '--rounds=1'])
            self.assertFalse((root / 'SHOULD_NOT_EXIST').exists())

    def test_literal_arguments_and_exit_status(self):
        self.invoke(oracle=False)

    def test_oracle_runfiles_and_arguments(self):
        self.invoke(oracle=True)

    def test_failure_and_completion_controls_forward_literally(self):
        self.invoke(oracle=False, expected_failure=4, completion_marker="done ; ' ")
