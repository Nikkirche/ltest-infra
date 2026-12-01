"""Inventory pinned upstream concurrency-test candidates for source review.

This is an audit aid, not a proof that a case creates workers. Native discovery,
helper/call-site review and worker-creation controls are required before marking
a repository's concurrent selection complete. No source or test is rewritten.
"""

import argparse
import ast
import hashlib
import json
from pathlib import Path, PurePosixPath
import re
import tarfile


SOURCE_SUFFIXES = {'.c', '.cc', '.cpp', '.cxx', '.h', '.hh', '.hpp', '.hxx',
                   '.ipp', '.inl', '.inc'}
VENDORED = {'third_party', 'third-party', '3rd-party', '3rdparty', 'vendor',
            'vendored', '_deps', 'external'}
TEST_PATH = re.compile(
    r'(^|[/_.-])(tests?|unittests?|testsuites?|gtests?|testing|regressions?)'
    r'([/_.-]|$)|[A-Z][A-Za-z0-9]*Tests?\.[^.]+$|\.t\.(?:cpp|cc|cxx)$', re.I)
SIGNALS = {
    'worker_creation': re.compile(
        r'\b(?:pthread_create|thrd_create|CreateThread|_beginthreadex|'
        r'g_thread_new|uv_thread_create|simple_thread|SimpleThread|lw_thread_create|'
        r'avpriv_slicethread_create|ff_thread_init|av_thread_message_queue_alloc)\s*\('
        r'|\b(?:std|boost)::(?:j?thread|thread_group|async)\b'
        r'|\b(?:[A-Za-z_]\w*_)?(?:thread_(?:create|start)|create_thread|start_thread)\s*\('
        r'|\b(?:[A-Za-z_]\w*::)*(?:Thread|ThreadWithParam)\b'
        r'|\b(?:BOOST_THREAD|BOOST_INTERPROCESS_THREAD|pthread_create)\b'),
    'concurrent_execution': re.compile(
        r'\b(?:[A-Za-z_]\w*::)*(?:ThreadPool|thread_pool|threadpool|Executor|'
        r'executor|Scheduler|single_thread_context|static_thread_pool|'
        r'ParallelFor|NativeParallelFor|parallel_for|parallel_invoke|'
        r'parallel_for_each|concurrent_execute|RunTasks)\b'
        r'|\b(?:start_thread|create_thread|launch_threads|spawn|co_spawn)\s*\('),
    'synchronization': re.compile(
        r'\b(?:std|boost)::(?:mutex|recursive_mutex|timed_mutex|shared_mutex|'
        r'condition_variable|barrier|latch|counting_semaphore|binary_semaphore)\b'
        r'|\b(?:pthread_(?:mutex|cond|rwlock|barrier)_\w+|'
        r'atomic_(?:load|store|exchange|compare_exchange)\w*)\s*\('
        r'|\b(?:std|boost)::atomic\b|\bthread_local\b'),
}
FRAMEWORK = re.compile(
    r'\b(?:TEST(?:_F|_P|_CASE|_SUITE)?|TYPED_TEST|TEST_CASE(?:_FIXTURE)?|'
    r'SCENARIO|BOOST_AUTO_TEST_CASE|BOOST_FIXTURE_TEST_CASE|TEST_P)\s*\(')


def registry(workspace):
    archives = []
    for node in ast.parse((workspace / 'MODULE.bazel').read_text()).body:
        if (isinstance(node, ast.Expr) and isinstance(node.value, ast.Call)
                and ast.unparse(node.value.func) == 'http_archive'):
            archives.append({kw.arg: ast.literal_eval(kw.value)
                             for kw in node.value.keywords})
    table = (workspace / 'docs/catalog.md').read_text().split(
        '## Source catalog and PCT coverage', 1)[1].split('\n## ', 1)[0]
    projects = []
    for line in table.splitlines():
        if not line.startswith('| ['):
            continue
        columns = [value.strip() for value in line.split('|')[1:-1]]
        url = re.search(r'\]\(([^)]*)\)', columns[0]).group(1)
        revision = url.rsplit('/', 1)[1]
        choices = [a for a in archives if revision in a['urls'][0]]
        if len(choices) != 1:
            raise RuntimeError('ambiguous catalog pin: ' + url)
        archive = choices[0]
        projects.append(dict(repository='/'.join(url.split('/')[3:5]),
                             archive=archive['name'], revision=revision,
                             url=archive['urls'][0], sha256=archive['sha256'],
                             strip_prefix=archive['strip_prefix'],
                             current_targets=columns[1], current_selection=columns[2],
                             current_configuration=columns[3]))
    return projects


def inspect(project, cache):
    archive = cache / project['sha256'] / 'file'
    digest = hashlib.sha256(archive.read_bytes()).hexdigest()
    if digest != project['sha256']:
        raise RuntimeError('archive checksum mismatch: ' + project['archive'])
    candidates, test_files, registrations = [], 0, 0
    with tarfile.open(archive) as source:
        prefix = project['strip_prefix'] + '/'
        for member in source:
            if not member.isfile() or not member.name.startswith(prefix):
                continue
            relative = member.name[len(prefix):]
            path = PurePosixPath(relative)
            if (path.suffix not in SOURCE_SUFFIXES or
                    set(path.parts) & VENDORED or not TEST_PATH.search(relative)):
                continue
            test_files += 1
            raw = source.extractfile(member).read()
            text = raw.decode('utf-8', errors='replace')
            declarations = len(FRAMEWORK.findall(text))
            registrations += declarations
            hits = []
            lines = text.splitlines()
            for kind, pattern in SIGNALS.items():
                for match in pattern.finditer(text):
                    line = text.count('\n', 0, match.start()) + 1
                    snippet = lines[line - 1].strip()[:240]
                    hits.append(dict(kind=kind, line=line, snippet=snippet))
            if hits:
                candidates.append(dict(path=relative, sha256=hashlib.sha256(raw).hexdigest(),
                                       declarations=declarations, signals=hits))
    return dict(**project, archive_verified=True, test_source_files=test_files,
                framework_declarations=registrations, candidates=candidates,
                review_status='needs-source-review',
                review_note='Signals include declarations/comments and helper code; '
                            'transitive helper-only tests can be absent. No completeness claim.')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--workspace', type=Path, required=True)
    parser.add_argument('--archive-cache', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    projects = registry(args.workspace)
    results = []
    for index, project in enumerate(projects, 1):
        results.append(inspect(project, args.archive_cache))
        if index % 20 == 0:
            print(f'{index}/{len(projects)} pinned archives inspected', flush=True)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(dict(projects=results), indent=2) + '\n')
    print(f'{len(results)} projects; '
          f'{sum(p["test_source_files"] for p in results)} test/helper source files; '
          f'{sum(len(p["candidates"]) for p in results)} concurrency candidates', flush=True)


if __name__ == '__main__':
    main()
