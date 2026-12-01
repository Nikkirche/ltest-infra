"""Import self-contained commands from the pinned upstream make -n V=1 output.

Run configure and the complete native FATE controls before importing. Pass the
main dry run plus explicitly selected standalone FATE targets as --dry-run-file.
The generated profiles retain upstream arguments, fixtures and comparators.
"""

import argparse
import json
from pathlib import Path
import pprint
import shlex
import shutil


# Source-audited workloads, verified with a native pthread_create interposer.
THREADED_PROGRAMS = {
    'libavutil/tests/cpu_init',
    'libavformat/tests/fifo_muxer',
    'libswscale/tests/unscaled_threaded',
    'tests/api/api-threadmessage-test',
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--dry-run-file', type=Path, action='append', required=True)
    parser.add_argument('--source-dir', type=Path, required=True)
    parser.add_argument('--build-dir', type=Path, required=True)
    parser.add_argument('--output-dir', type=Path, default=Path(__file__).parent,
                        help='Directory containing this project\'s FATE metadata')
    args = parser.parse_args()
    rows = {}
    for path in args.dry_run_file:
        for line in path.read_text().splitlines():
            if '/fate-run.sh ' not in line:
                continue
            tokens = shlex.split(line)
            index = next(i for i, token in enumerate(tokens)
                         if token.endswith('/fate-run.sh'))
            fields = tokens[index + 1:]
            rows[fields[0]] = dict(name=fields[0], command=shlex.split(fields[4]),
                                   args=fields)
    # An upstream, self-contained regression with no FATE registration.
    program = 'libswresample/tests/swresample_resample_realloc'
    if not (args.source_dir / (program + '.c')).is_file():
        raise RuntimeError('the pinned resampling regression is missing')
    name = 'fate-swr-resample-realloc'
    rows[name] = dict(name=name, command=['run', program],
                      args=[name, '', '', str(args.build_dir), 'run ' + program,
                            'null'] + [''] * 14)
    cases, native_checks = [], []
    for row in rows.values():
        command, fields, name = row['command'], row['args'], row['name']
        if command[0] in ('runlocal', 'cat') or command[1] == 'libswscale/uops_macros_gen':
            native_checks.append(dict(name=name, reason='native source/code-generation check'))
            continue
        if command[0] not in ('run', 'runecho'):
            raise RuntimeError('unsupported FATE command: ' + repr(command))
        data, app_args = [], []
        for argument in command[2:]:
            if argument == '|':
                break
            if argument.startswith(str(args.build_dir) + '/tests/data/'):
                relative = argument.split('/tests/data/', 1)[1]
                fixture = 'fixtures/' + relative
                destination = args.output_dir / fixture
                if command[1] in THREADED_PROGRAMS:
                    destination.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copy2(args.build_dir / 'tests/data' / relative, destination)
                label = '//projects/ffmpeg:fate/' + fixture
            elif argument.startswith(str(args.source_dir) + '/'):
                label = '@ffmpeg//:' + str(Path(argument).relative_to(args.source_dir))
            elif argument.startswith('/'):
                raise RuntimeError('undeclared absolute argument: ' + argument)
            else:
                app_args.append(argument)
                continue
            data.append(label)
            app_args.append('$(location ' + label + ')')
        comparison, reference = fields[5] or 'diff', None
        if comparison != 'null' and fields[6] != '/dev/null':
            relative = fields[6] or 'tests/ref/fate/' + name.removeprefix('fate-')
            if relative.startswith(str(args.source_dir) + '/'):
                relative = str(Path(relative).relative_to(args.source_dir))
            if not (args.source_dir / relative).is_file():
                raise RuntimeError('missing FATE reference: ' + relative)
            reference = '@ffmpeg//:' + relative
        oracle = ['--name=' + name, '--comparison=' + comparison]
        for index, key, default in [(7, 'fuzz', '1'), (11, 'shift', '0'),
                                    (12, 'target', '0'), (13, 'size-tolerance', '0'),
                                    (14, 'unit', '2')]:
            if fields[index] and fields[index] != default:
                oracle.append('--' + key + '=' + fields[index])
        if command[1] == 'tests/checkasm/checkasm':
            oracle.append('--checkasm')
            app_args.append('1729')  # Supported fixed Checkasm data seed for replay.
        if '|' in command:
            if command[command.index('|'):] != ['|', 'do_md5sum', '|', 'cut', '-d ', '-f1']:
                raise RuntimeError('unsupported FATE pipeline: ' + repr(command))
            oracle.append("--command-tail= | do_md5sum | cut -d ' ' -f1")
        cases.append(dict(name='ffmpeg_' + name.replace('-', '_'), program=command[1],
                          app_args=app_args, data=data, oracle_args=oracle,
                          output_reference=reference))
    inventory = cases
    cases = [case for case in inventory if case['program'] in THREADED_PROGRAMS]
    programs = sorted({case['program'] for case in cases})
    upstream = args.output_dir
    upstream.mkdir(parents=True, exist_ok=True)
    (upstream / 'ffmpeg_cases.bzl').write_text(
        '"""Generated by import_ffmpeg_fate.py from the pinned native FATE graph."""\n\n'
        'FFMPEG_PROGRAMS = ' + pprint.pformat(programs, width=100) +
        '\n\nFFMPEG_CASES = ' + pprint.pformat(cases, width=100, sort_dicts=False) + '\n')
    for filename, value in [('ffmpeg_manifest.json', dict(programs=programs)),
                             ('ffmpeg_controls.json', cases),
                             ('ffmpeg_inventory.json', [dict(case, enabled=case['program'] in THREADED_PROGRAMS) for case in inventory]),
                             ('ffmpeg_native_checks.json', native_checks)]:
        (upstream / filename).write_text(json.dumps(value, indent=2) + '\n')
    print(f'{len(cases)} threaded profiles from {len(inventory)} inventoried cases, {len(programs)} programs, '
          f'{len(native_checks)} native checks')


if __name__ == '__main__':
    main()
