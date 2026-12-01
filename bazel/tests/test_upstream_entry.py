"""Consumer entry adapters must execute inside the actual LTest child."""

import importlib.util
import os
from pathlib import Path
import re
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]
SDK = Path('/opt/ltest/lib/ltest')


def module(name):
    spec = importlib.util.spec_from_file_location(name, ROOT / 'projects/ffmpeg/fate' / (name + '.py'))
    result = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(result)
    return result


ffmpeg = module('build_ffmpeg_tests')


def compile_source(root, name, text, instrumented=False):
    source, obj = root / (name + '.c'), root / (name + '.o')
    source.write_text(text)
    command = ['clang-19', '-O1', '-UNDEBUG']
    if instrumented:
        command += ['-fpass-plugin=' + str(SDK / 'libYieldPassExternal.so.19.1')]
    subprocess.run([*command, '-c', str(source), '-o', str(obj)], check=True)
    return obj


def rename(obj, symbol):
    subprocess.run(['llvm-objcopy-19', '--redefine-sym=' + symbol + '=ltest_original_test_main',
                    str(obj)], check=True)


def link(root, objects, options=()):
    binary = root / 'consumer'
    subprocess.run(['clang-19', *map(str, objects), '-L' + str(SDK),
                    '-Wl,-rpath,' + str(SDK), '-Wl,--export-dynamic',
                    '-lruntime', '-pthread', *options, '-o', str(binary)], check=True)
    return binary


def execute(binary, arguments=()):
    environment = dict(os.environ, LD_PRELOAD=str(SDK / 'libpreload_with_main.so'))
    return subprocess.run([str(binary), '--strategy=pct', '--seed=1729', '--rounds=1',
                           '--', *arguments], env=environment,
                          stdout=subprocess.PIPE, stderr=subprocess.PIPE)


class UpstreamEntryTest(unittest.TestCase):
    def test_implicit_return_and_output_capture_inside_child(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            obj = compile_source(root, 'original', '#include <stdio.h>\n'
                                 'int main(void) { puts("unchanged main"); }\n', True)
            rename(obj, 'test_main')
            bridge = root / 'bridge.c'
            ffmpeg.write_output_bridge(bridge, instrumented=True)
            result = execute(link(root, [obj, bridge]))
            self.assertEqual(result.returncode, 0, result.stderr)
            blocks = re.findall(b'LTEST_FATE_OUTPUT_BEGIN\n(.*?)LTEST_FATE_OUTPUT_END\n',
                                result.stdout, re.DOTALL)
            self.assertEqual(blocks, [b'unchanged main\n'])

    def test_native_engine_calls_instrumented_threaded_body(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            body = compile_source(root, 'body', '#include <assert.h>\n#include <pthread.h>\n'
                                  'static int value;\n'
                                  'static void *worker(void *p) { value = 7; return 0; }\n'
                                  'void consume(void) { pthread_t t;\n'
                                  ' assert(pthread_create(&t, 0, worker, 0) == 0);\n'
                                  ' assert(pthread_join(t, 0) == 0); assert(value == 7); }\n', True)
            engine = compile_source(root, 'engine', 'void consume(void);\n'
                                    'int main(int argc, char **argv) { consume(); }\n')
            rename(engine, 'main')
            bridge, loader = root / 'bridge.c', root / 'loader.c'
            ffmpeg.write_output_bridge(bridge, instrumented=True)
            ffmpeg.write_framework_loader(loader)
            result = execute(link(root, [body, engine, bridge, loader]))
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertIn(b'LTEST_FATE_OUTPUT_BEGIN\nLTEST_FATE_OUTPUT_END\n', result.stdout)



if __name__ == '__main__':
    unittest.main()
