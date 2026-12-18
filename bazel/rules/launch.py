"""Invoke the farm adapter with literal arguments and resolved Bazel runfiles."""

import json
import os
from pathlib import Path
import sys


def main():
    config = json.loads(Path(sys.argv[1]).read_text())
    root = Path(os.environ['TEST_SRCDIR']) / os.environ['TEST_WORKSPACE']
    command = [sys.executable, str(root / config['runner'])]
    command += [str(root / config[key]) for key in ('binary', 'discovery', 'preload')]
    command += ['--framework=' + config['framework'],
                '--strategy=' + config['strategy'],
                '--case-filter=' + config['case_filter']]
    command += ['--app-arg=' + (str(root / arg['runfile']) if 'runfile' in arg
                              else arg['literal']) for arg in config['app_args']]
    if config.get('expected_failure'):
        command.append('--expected-failure=' + str(config['expected_failure']))
    if config.get('completion_marker'):
        command.append('--completion-marker=' + config['completion_marker'])
    for field, option in [('completion_markers', '--require-marker'),
                          ('upstream_cases', '--upstream-case'),
                          ('upstream_boost_cases', '--upstream-boost-case')]:
        command += [option + '=' + value for value in config.get(field, [])]
    if config['oracle']:
        command.append('--oracle=' + str(root / config['oracle']))
        if config['output_reference']:
            command.append('--output-reference=' + str(root / config['output_reference']))
        command += ['--oracle-arg=' + arg for arg in config['oracle_args']]
    os.execv(sys.executable, command + sys.argv[2:])


if __name__ == '__main__':
    main()
