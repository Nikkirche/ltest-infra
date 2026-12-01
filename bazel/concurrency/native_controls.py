"""Discover selected native cases and retain thread/exit/report evidence."""

import argparse
import fnmatch
import json
import os
from pathlib import Path
import re
import subprocess
import time
import xml.etree.ElementTree as ET

from metadata import load_profiles


def discover(binary, framework, expression, directory):
    if framework == 'doctest':
        patterns = expression.split(',')
        included = [p for p in patterns if not p.startswith('!')]
        excluded = [p[1:] for p in patterns if p.startswith('!')]
        arguments = ['--reporters=xml', '--no-colors=true',
                     '--test-case=' + (','.join(included) or '*'), '--order-by=name']
        if excluded:
            arguments.append('--test-case-exclude=' + ','.join(excluded))
        query = subprocess.check_output([str(binary), *arguments, '--list-test-cases'])
        names = [case.attrib['name'] for case in ET.fromstring(query).findall('TestCase')]
    elif framework == 'catch2':
        arguments = [expression, '--order=lex', '--reporter=xml',
                     '--colour-mode=none', '--rng-seed=1729']
        query = subprocess.check_output([str(binary), *arguments, '--list-tests'])
        names = [case.findtext('Name') for case in ET.fromstring(query).findall('TestCase')]
    elif framework == 'gtest':
        arguments = []
        query = subprocess.check_output([str(binary), '--gtest_list_tests',
                                         '--gtest_color=no', '--gtest_output=',
                                         '--gtest_filter=' + expression])
        names, group = [], ''
        for line in query.decode().splitlines():
            name = line.split('#', 1)[0].strip()
            if not line.startswith(' ') and name.endswith('.'):
                group = name
            elif line.startswith('  ') and name and group:
                full = group + name
                if not any(part.startswith('DISABLED_')
                           for part in full.replace('.', '/').split('/')):
                    names.append(full)
    elif framework == 'minitest':
        arguments = []
        result = subprocess.run([str(binary), '--run'], stdout=subprocess.PIPE,
                                stderr=subprocess.STDOUT)
        if result.returncode != 255:
            raise RuntimeError('minitest did not return its discovery status')
        query = result.stdout
        listing = query.decode().split('   Supported tests are:\n', 1)
        if len(listing) != 2:
            raise RuntimeError('missing minitest listing')
        patterns = expression.split(',')
        names = []
        for line in listing[1].splitlines():
            if not line.startswith('      '):
                break
            name = line.strip()
            if any(fnmatch.fnmatchcase(name, pattern) for pattern in patterns):
                names.append(name)
    elif framework in ('executable', 'catch2-v2'):
        arguments, names, query = [], [binary.name], b'whole upstream executable\n'
    else:
        raise RuntimeError('unsupported native framework: ' + framework)
    (directory / 'discovery.txt').write_bytes(query)
    if (not names or any(not name for name in names)
            or framework != 'doctest' and len(names) != len(set(names))):
        raise RuntimeError('empty or invalid native selection')
    return arguments, names


def check_boost_report(log, expected_names):
    reports = re.findall(rb'<TestResult\b.*?</TestResult>', log, re.S)
    if len(reports) != 1:
        return False
    root = ET.fromstring(reports[0])
    cases = root.findall('.//TestCase')
    suite = root.find('TestSuite')
    return (sorted(c.get('name') for c in cases) == sorted(expected_names)
            and all(c.get('result') == 'passed' for c in cases)
            and suite.get('result') == 'passed'
            and suite.get('test_cases_passed') == str(len(expected_names))
            and suite.get('test_cases_failed') == '0'
            and suite.get('assertions_failed') == '0')


def check_report(framework, log, report, name, upstream_case=None,
                 completion_markers=(), stderr_log=b''):
    if not all(marker.encode() in log + stderr_log for marker in completion_markers):
        return False
    if framework == 'executable':
        # The caller requires exit zero from the unchanged assertion harness.
        return True
    if framework == 'minitest':
        return b'All selected tests passed.' in log and b'Test(s) failed!' not in log
    if framework == 'catch2-v2':
        root = ET.fromstring(log)
        cases = root.findall('Group/TestCase')
        expected = upstream_case if isinstance(upstream_case, list) else [upstream_case]
        return (sorted(c.get('name') for c in cases) == sorted(expected)
                and root.find('OverallResults').get('failures') == '0'
                and all(c.find('OverallResult').get('success') == 'true' for c in cases))
    if framework == 'gtest':
        cases = ET.parse(report).findall('.//testcase')
        return (len(cases) == 1 and cases[0].get('status') == 'run'
                and cases[0].get('classname') + '.' + cases[0].get('name') == name
                and cases[0].find('skipped') is None
                and cases[0].find('failure') is None)
    root = ET.fromstring(log)
    if framework == 'doctest':
        cases = [case for case in root.findall('.//TestCase')
                 if case.get('skipped') != 'true']
        return (len(cases) == 1 and cases[0].get('name') == name
                and root.find('OverallResultsAsserts').get('failures') == '0'
                and cases[0].find('OverallResultsAsserts').get('test_case_success') == 'true')
    cases = root.findall('TestCase')
    return (len(cases) == 1 and cases[0].get('name') == name.strip()
            and root.find('OverallResults').get('failures') == '0')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--profiles', type=Path, required=True,
                        help='Project directory, projects root or JSON snapshot')
    parser.add_argument('--bin-dir', type=Path, required=True)
    parser.add_argument('--probe', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--timeout', type=int, default=30)
    parser.add_argument('--audit-existing', action='store_true')
    parser.add_argument('--discover-only', action='store_true')
    args = parser.parse_args()
    if args.audit_existing:
        path = args.output / 'native-controls.json'
        results = json.loads(path.read_text())
        for group in results:
            framework = group['profile']['framework']
            for case in group['cases']:
                work = args.output / group['profile']['name'] / f'case-{case["ordinal"]}'
                case['complete_report'] = False
                if case['exit_code'] == 0:
                    case['complete_report'] = check_report(
                        framework, (work / 'stdout.log').read_bytes(),
                        work / 'native.xml', case['name'],
                        group['profile'].get('upstream_cases', group['profile'].get('upstream_case')),
                        group['profile'].get('completion_markers', []),
                        (work / 'stderr.log').read_bytes())
                    if case['complete_report'] and group['profile'].get('upstream_boost_cases'):
                        case['complete_report'] = check_boost_report(
                            (work / 'stdout.log').read_bytes(),
                            group['profile']['upstream_boost_cases'])
        path.write_text(json.dumps(results, indent=2) + '\n')
        print(f'{sum(len(group["cases"]) for group in results)} native reports audited')
        return
    results = []
    args.output.mkdir(parents=True, exist_ok=True)
    for profile in load_profiles(args.profiles):
        directory = args.output / profile['name']
        directory.mkdir(exist_ok=True)
        binary = (args.bin_dir / profile['discovery'].removeprefix(':')).resolve()
        filters, names = discover(binary, profile['framework'], profile['case_filter'], directory)
        locations = []
        if profile['framework'] == 'doctest':
            locations = [dict(filename=c.get('filename'), line=c.get('line'))
                         for c in ET.parse(directory / 'discovery.txt').findall('TestCase')]
            if len({(c['filename'], c['line']) for c in locations}) != len(locations):
                raise RuntimeError('ambiguous doctest source locations')
        if 'native_case_names' in profile:
            expected = (profile['native_case_names'] if profile['framework'] not in ('executable', 'catch2-v2')
                        else [binary.name])
            if names != expected:
                raise RuntimeError('native discovery differs from reviewed case names: '
                                   + profile['name'])
            if 'native_case_locations' in profile and locations != profile['native_case_locations']:
                raise RuntimeError('native source locations differ from reviewed cases')
        if args.discover_only:
            if 'native_case_names' not in profile:
                raise RuntimeError('discovery audit requires reviewed case names')
            results.append(dict(profile=profile['name'], discovered_case_names=names,
                                discovered_locations=locations, discovery_only=True))
            (args.output / 'discovery-audit.json').write_text(json.dumps(results, indent=2) + '\n')
            print(profile['name'], len(names), 'reviewed cases discovered', flush=True)
            continue
        records = []
        for index, name in enumerate(names):
            work = directory / f'case-{index + 1}'
            work.mkdir(exist_ok=True)
            report, events = work / 'native.xml', work / 'threads.events'
            events.write_bytes(b'')
            if profile['framework'] == 'gtest':
                arguments = ['--gtest_filter=' + name, '--gtest_color=no',
                             '--gtest_output=xml:' + str(report)]
            elif profile['framework'] == 'doctest':
                arguments = [*filters, '--first=' + str(index + 1), '--last=' + str(index + 1)]
            elif profile['framework'] == 'catch2':
                arguments = [*filters, '--shard-count=' + str(len(names)),
                             '--shard-index=' + str(index)]
            elif profile['framework'] == 'minitest':
                arguments = ['--disable-prompt', '--run', name]
            else:
                arguments = []
            arguments += profile.get('app_args', [])
            command = ['/usr/bin/timeout', '--signal=TERM', '--kill-after=5',
                       str(args.timeout), '/usr/bin/env', 'LD_PRELOAD=' + str(args.probe),
                       'LTEST_NATIVE_THREAD_EVENTS=' + str(events), str(binary), *arguments]
            start = time.monotonic()
            with (work / 'stdout.log').open('wb') as stdout, (work / 'stderr.log').open('wb') as stderr:
                result = subprocess.run(command, cwd=work, stdout=stdout, stderr=stderr)
            complete = False
            if result.returncode == 0:
                try:
                    complete = check_report(profile['framework'], (work / 'stdout.log').read_bytes(),
                                            report, name,
                                            profile.get('upstream_cases', profile.get('upstream_case')),
                                            profile.get('completion_markers', []),
                                            (work / 'stderr.log').read_bytes())
                    if complete and locations:
                        selected = [c for c in ET.parse(work / 'stdout.log').findall('.//TestCase')
                                    if c.get('skipped') != 'true']
                        complete = (dict(filename=selected[0].get('filename'),
                                         line=selected[0].get('line')) == locations[index])
                    if complete and profile.get('upstream_boost_cases'):
                        complete = check_boost_report(
                            (work / 'stdout.log').read_bytes(),
                            profile['upstream_boost_cases'])
                except (OSError, ET.ParseError, AttributeError):
                    complete = False
            records.append(dict(name=name, ordinal=index + 1, exit_code=result.returncode,
                                complete_report=complete, pthread_creations=len(events.read_bytes()),
                                seconds=time.monotonic() - start))
            if locations:
                records[-1]['source_location'] = locations[index]
            print(profile['name'], name, records[-1]['exit_code'],
                  records[-1]['pthread_creations'], complete, flush=True)
        results.append(dict(profile=profile, cases=records))
        (args.output / 'native-controls.json').write_text(json.dumps(results, indent=2) + '\n')


if __name__ == '__main__':
    main()
