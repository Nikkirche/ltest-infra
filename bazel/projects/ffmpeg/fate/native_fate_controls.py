"""Validate the included upstream entry points and original FATE output oracle."""

import json
import os
from pathlib import Path
import re
import subprocess
import sys
import time

ROOT = Path(os.environ['TEST_SRCDIR'])
WORKSPACE = ROOT / os.environ['TEST_WORKSPACE']
OUTPUT = Path(os.environ['TEST_UNDECLARED_OUTPUTS_DIR'])


def location(label):
    if label.startswith('@ffmpeg//:'):
        matches = list(ROOT.glob('*ffmpeg*/' + label.split('//:', 1)[1]))
        if len(matches) != 1:
            raise RuntimeError('missing or ambiguous reference: ' + label)
        return matches[0]
    if label.startswith('//'):
        package, name = label[2:].split(':', 1)
        return WORKSPACE / package / name
    return WORKSPACE / label.removeprefix(':')


def compare(case, stdout, stderr, reference=None):
    return subprocess.run(
        ['/usr/bin/python3', str(WORKSPACE / 'projects/ffmpeg/fate/fate_oracle.py'),
         '--input', str(stdout), '--stderr', str(stderr), '--reference',
         str(reference or (location(case['output_reference'])
                           if case['output_reference'] else '/dev/null')),
         *case['oracle_args']], stdout=subprocess.PIPE, stderr=subprocess.STDOUT)


def main():
    cases = json.loads((WORKSPACE / 'projects/ffmpeg/fate/ffmpeg_controls.json').read_text())
    OUTPUT.mkdir(parents=True, exist_ok=True)
    records = []
    for case in cases:
        name = case['name']
        arguments = [re.sub(r'\$\(location (.*?)\)',
                            lambda match: str(location(match[1])), argument)
                     for argument in case['app_args']]
        start = time.monotonic()
        work = OUTPUT / (name + '.work')
        work.mkdir()
        result = subprocess.run(
            [str(WORKSPACE / 'coverage/ffmpeg/native' / case['program']), *arguments],
            stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=120, cwd=work)
        (OUTPUT / (name + '.log')).write_bytes(result.stdout + b'\n' + result.stderr)
        blocks = re.findall(b'LTEST_FATE_OUTPUT_BEGIN\n(.*?)LTEST_FATE_OUTPUT_END\n',
                            result.stdout, re.DOTALL)
        # Some original C mains call exit(0). Native subprocess completion
        # proves they finished even though control never returned to the bridge.
        # Instrumented attempts still require a complete LTest runtime report.
        native_exit = not blocks and result.stdout.count(b'LTEST_FATE_OUTPUT_BEGIN\n') == 1
        if native_exit and result.returncode == 0:
            blocks = [result.stdout.split(b'LTEST_FATE_OUTPUT_BEGIN\n', 1)[1]]
        if result.returncode or len(blocks) != 1:
            raise RuntimeError(f'{name}: invalid native execution ({result.returncode})')
        stdout, stderr = OUTPUT / (name + '.stdout'), OUTPUT / (name + '.stderr')
        stdout.write_bytes(blocks[0])
        stderr.write_bytes(result.stderr)
        oracle = compare(case, stdout, stderr)
        (OUTPUT / (name + '.oracle.log')).write_bytes(oracle.stdout)
        records.append(dict(name=name, exit_code=oracle.returncode,
                            main_calls_exit=native_exit,
                            seconds=time.monotonic() - start))
        print(name, oracle.returncode, flush=True)
        if oracle.returncode not in (0, 77):
            print(oracle.stdout.decode(errors='backslashreplace'), file=sys.stderr)
            raise RuntimeError(name + ': native FATE comparison failed')
    # An intentionally wrong output must fail; a missing reference is infra.
    case = next(case for case in cases if case['output_reference'] and
                '--comparison=diff' in case['oracle_args'])
    wrong, stderr = OUTPUT / 'wrong.stdout', OUTPUT / 'negative.stderr'
    wrong.write_bytes(b'intentionally incorrect output\n')
    stderr.write_bytes(b'')
    mismatch = compare(case, wrong, stderr)
    missing = compare(case, wrong, stderr, OUTPUT / 'missing-reference')
    (OUTPUT / 'oracle-negative.log').write_bytes(mismatch.stdout + missing.stdout)
    if (mismatch.returncode, missing.returncode) != (1, 2):
        raise RuntimeError('FATE oracle failed its mismatch/infrastructure controls')
    (OUTPUT / 'native-controls.json').write_text(json.dumps(records, indent=2))
    print(f'{len(records)} native controls; '
          f'{sum(record["exit_code"] == 77 for record in records)} CPU-inactive Checkasm cases')


if __name__ == '__main__':
    main()
