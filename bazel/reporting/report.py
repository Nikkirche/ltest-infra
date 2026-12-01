"""Import a campaign, generate an Allure 3 report, or serve saved reports."""

import argparse
import fcntl
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import json
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

from import_results import convert, write_json


def generate(args):
    store = args.store.resolve()
    store.mkdir(parents=True, exist_ok=True)
    if not re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9_.-]*', args.name):
        raise ValueError('report name must contain letters, digits, dots, _ or -')
    destination = store / args.name
    with (store / '.generate.lock').open('w') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        if destination.exists():
            raise ValueError('report already exists: ' + args.name)
        with tempfile.TemporaryDirectory(prefix='.import-', dir=store) as temporary:
            work = Path(temporary)
            summary = convert(args.events, args.testlogs, work / 'allure-results',
                              args.revision, args.projects,
                              native_targets=getattr(args, 'native_target', []))
            for previous in store.glob('*/summary.json'):
                if previous.parent.is_symlink():
                    continue
                if json.loads(previous.read_text()).get('invocation') == summary['invocation']:
                    raise ValueError('this Bazel invocation was already imported')
            history = store / 'history.jsonl'
            if history.exists():
                shutil.copyfile(history, work / 'history.jsonl')
            config = dict(name='LTest: ' + args.name,
                          output=str(work / 'report'),
                          historyPath=str(work / 'history.jsonl'),
                          historyBaseUrl=args.base_url.rstrip('/') + '/' +
                                         args.name + '/report/',
                          plugins=dict(awesome=dict(options=dict(
                              singleFile=False,
                              groupBy=['parentSuite', 'suite', 'subSuite']))))
            write_json(work / 'allurerc.json', config)
            subprocess.run(['allure', 'generate', str(work / 'allure-results'),
                            '--config', str(work / 'allurerc.json')], check=True)
            write_json(work / 'summary.json', summary)
            # Keep the exact input stream with the report for later inspection.
            shutil.copyfile(args.events, work / 'events.json')
            if not (work / 'report/index.html').is_file():
                raise ValueError('Allure did not produce report/index.html')
            work.rename(destination)
            shutil.copyfile(destination / 'history.jsonl', store / '.history.next')
            (store / '.history.next').replace(history)
            latest = store / '.latest.next'
            latest.symlink_to(args.name + '/report', target_is_directory=True)
            latest.replace(store / 'latest')
    print(json.dumps(summary, indent=2))
    print('Report: ' + args.base_url.rstrip('/') + '/' + args.name + '/report/')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    subparsers = parser.add_subparsers(dest='command', required=True)
    generate_parser = subparsers.add_parser('generate', help='Import one BEP campaign')
    generate_parser.add_argument('--events', type=Path, required=True)
    generate_parser.add_argument('--testlogs', type=Path, required=True)
    generate_parser.add_argument('--name', required=True)
    generate_parser.add_argument('--revision', default='unspecified')
    generate_parser.add_argument('--projects', type=Path)
    generate_parser.add_argument('--native-target', action='append', default=[],
                                 help='Native test label for BEP without native tags')
    generate_parser.add_argument('--store', type=Path, default=Path('/reports'))
    generate_parser.add_argument('--base-url', default='http://localhost:8081')
    serve_parser = subparsers.add_parser('serve', help='Serve the persistent report store')
    serve_parser.add_argument('--store', type=Path, default=Path('/reports'))
    serve_parser.add_argument('--bind', default='127.0.0.1')
    serve_parser.add_argument('--port', type=int, default=8081)
    args = parser.parse_args()
    if args.command == 'generate':
        try:
            generate(args)
        except (OSError, ValueError, KeyError, subprocess.CalledProcessError) as error:
            parser.exit(1, f'Allure import failed: {error}\n')
    else:
        args.store.mkdir(parents=True, exist_ok=True)
        handler = partial(SimpleHTTPRequestHandler, directory=str(args.store))
        with ThreadingHTTPServer((args.bind, args.port), handler) as server:
            print(f'LTest reports: http://localhost:{args.port}/latest/', flush=True)
            server.serve_forever()


if __name__ == '__main__':
    main()
