"""Build unchanged FFmpeg programs with native host tools and Checkasm engine."""

import argparse
import json
from pathlib import Path
import shutil
import subprocess
import tempfile

OPTIONS = [
    '--cc=clang-19', '--cxx=clang++-19', '--host-cc=clang-19',
    '--disable-autodetect', '--disable-programs', '--disable-doc',
    '--enable-gpl', '--enable-version3',
]


def write_output_bridge(path, instrumented=False):
    # The LLVM plugin has already lowered C main (including its implicit return)
    # to test_main. Keep output capture inside the scheduled child entry point.
    original = 'ltest_original_test_main' if instrumented else '__real_main'
    name = 'test_main' if instrumented else '__wrap_main'
    path.write_text(
        '#include <stdio.h>\n'
        f'int {original}(int, char **);\n'
        f'int {name}(int argc, char **argv) {{\n'
        '  fputs("LTEST_FATE_OUTPUT_BEGIN\\n", stdout); fflush(stdout);\n'
        f'  int result = {original}(argc, argv);\n'
        '  fflush(stdout); fputs("LTEST_FATE_OUTPUT_END\\n", stdout);\n'
        '  fflush(stdout); return result;\n}\n')


def write_framework_loader(path):
    # Checkasm's original main remains native, renamed after compilation.
    path.write_text('int ltest_main(int, char **) __attribute__((weak));\n'
                    'int main(int argc, char **argv) {\n'
                    '  return ltest_main ? ltest_main(argc, argv) : 2;\n}\n')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('project', choices=['ffmpeg'])
    parser.add_argument('--source', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--manifest', type=Path, required=True)
    parser.add_argument('--plugin', type=Path)
    parser.add_argument('--runtime', type=Path)
    args = parser.parse_args()
    source, output = args.source.resolve(), args.output.resolve()
    plugin = args.plugin.resolve() if args.plugin else None
    runtime = args.runtime.resolve() if args.runtime else None
    programs = json.loads(args.manifest.read_text())['programs']
    entries = [program + '.o' for program in programs]
    with tempfile.TemporaryDirectory(prefix='ltest-ffmpeg-') as directory:
        build = Path(directory)
        bridge, obj = build / 'output.c', build / 'output.o'
        write_output_bridge(bridge, instrumented=bool(plugin))
        subprocess.run(['clang-19', '-c', str(bridge), '-o', str(obj)], check=True)
        loader, loader_obj = build / 'loader.c', build / 'loader.o'
        write_framework_loader(loader)
        subprocess.run(['clang-19', '-c', str(loader), '-o', str(loader_obj)], check=True)
        link = [str(obj)]
        if plugin:
            link += ['-L' + str(runtime.parent), '-Wl,-rpath,/opt/ltest/lib/ltest',
                     '-Wl,--no-as-needed', '-lruntime', '-Wl,--export-dynamic']
        else:
            link += ['-Wl,--wrap=main']
        wrappers = {}
        for language, compiler in [('cc', 'clang-19'), ('cxx', 'clang++-19')]:
            wrapper = build / language
            wrapper.write_text(
                '#!/usr/bin/python3\nimport os, subprocess, sys\n'
                f'command = ["/usr/bin/{compiler}"]\n'
                'compile = "-c" in sys.argv\n'
                'native_engine = any("tests/checkasm/ext/" in a or '
                'a.endswith("tests/checkasm/checkasm.c") for a in sys.argv)\n'
                + (f'if compile and not native_engine: command += ["-fpass-plugin={plugin}"]\n'
                   if plugin else '')
                + f'if not compile: command += {link!r}\n'
                + (f'if not compile and "-o" in sys.argv and sys.argv[sys.argv.index("-o") + 1].endswith("tests/checkasm/checkasm"): command += ["{loader_obj}"]\n'
                   if plugin else '')
                + 'subprocess.run(command + sys.argv[1:], check=True)\n'
                + ('if compile and "-o" in sys.argv:\n'
                   '    output = sys.argv[sys.argv.index("-o") + 1]\n'
                   f'    if any(output.endswith(entry) for entry in {entries!r}):\n'
                   '        symbol = "main" if native_engine else "test_main"\n'
                   '        subprocess.run(["llvm-objcopy-19", "--redefine-sym=" + symbol + "=ltest_original_test_main", output], check=True)\n'
                   if plugin else ''))
            wrapper.chmod(0o755)
            wrappers[language] = str(wrapper)
        work = build / 'ffmpeg'
        work.mkdir()
        subprocess.run(['bash', str(source / 'configure'), *OPTIONS], cwd=work, check=True)
        # API rules load only for a FATE goal. fate-list runs no product tests.
        command = ['make', 'V=1', 'CC=' + wrappers['cc'], 'LD=' + wrappers['cc'],
                   'CXX=' + wrappers['cxx'], 'fate-list', *programs]
        subprocess.run([*command, '-n'], cwd=work, check=True, stdout=subprocess.DEVNULL)
        subprocess.run([*command, '-j2'], cwd=work, check=True, timeout=1800)
        for program in programs:
            destination = output / program
            destination.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(work / program, destination)
            destination.chmod(0o755)


if __name__ == '__main__':
    main()
