"""Audit downloaded BEP artifacts and exact native-case/seed coverage.

Accepts completed campaigns only. An incomplete or corrupted artifact set fails
the audit; reported target failures and incomplete executions remain separate
outcomes in the resulting JSON. A reported failure is not an upstream diagnosis.
"""

import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import re
import xml.etree.ElementTree as ET
import zipfile

from native_controls import check_boost_report
from metadata import load_profiles


def validate_pass(framework, source, case, log, profile):
    assert all(marker.encode() in log
               for marker in profile.get('completion_markers', []))
    if profile.get('upstream_boost_cases'):
        assert check_boost_report(log, profile['upstream_boost_cases'])
    if framework == 'gtest':
        root = ET.fromstring(source.read(f'case-{case["ordinal"]}.xml'))
        cases = root.findall('.//testcase')
        assert len(cases) == 1
        actual = cases[0]
        assert actual.get('classname') + '.' + actual.get('name') == case['name']
        assert actual.get('status') == 'run'
        assert actual.find('failure') is None and actual.find('skipped') is None
    elif framework == 'catch2-v2':
        reports = re.findall(rb'<Catch\b.*?</Catch>', log, re.S)
        assert len(reports) == 1
        root = ET.fromstring(reports[0])
        cases = root.findall('Group/TestCase')
        expected = profile.get('upstream_cases', [profile.get('upstream_case')])
        assert sorted(c.get('name') for c in cases) == sorted(expected)
        assert root.find('OverallResults').get('failures') == '0'
        assert all(c.find('OverallResult').get('success') == 'true' for c in cases)
    elif framework in ('doctest', 'catch2'):
        tag = b'doctest' if framework == 'doctest' else b'Catch2TestRun'
        reports = re.findall(b'<' + tag + rb'\b.*?</' + tag + b'>', log, re.S)
        assert len(reports) == 1
        root = ET.fromstring(reports[0])
        if framework == 'doctest':
            cases = [c for c in root.findall('.//TestCase')
                     if c.get('skipped') != 'true']
            assert len(cases) == 1 and cases[0].get('name') == case['name']
            assert cases[0].find('OverallResultsAsserts').get('test_case_success') == 'true'
            assert root.find('OverallResultsAsserts').get('failures') == '0'
            if 'source_location' in case:
                assert dict(filename=cases[0].get('filename'),
                            line=cases[0].get('line')) == case['source_location']
        else:
            cases = root.findall('TestCase')
            assert len(cases) == 1 and cases[0].get('name') == case['name'].strip()
            assert root.find('OverallResults').get('failures') == '0'
    elif framework == 'minitest':
        assert b'All selected tests passed.' in log
        assert b'Test(s) failed!' not in log
    else:
        assert framework == 'executable'  # Original assertion/exit-status contract.


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--events', type=Path, nargs='+', required=True)
    parser.add_argument('--artifacts', type=Path, required=True)
    parser.add_argument('--profiles', type=Path, required=True,
                        help='Project directory, projects root or JSON snapshot')
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    profiles = {p['name'] + '_pct': p
                for p in load_profiles(args.profiles)}
    records, actions, verified = [], [], 0
    for events in args.events:
        for line in events.read_text().splitlines():
            event = json.loads(line)
            if 'testResult' not in event:
                continue
            identity = event['id']['testResult']
            label = identity['label'].removeprefix('//:')
            profile = profiles[label]
            assert identity.get('attempt', 1) == 1, 'unexpected retry'
            outputs = event['testResult']['testActionOutput']
            zip_output = next(o for o in outputs
                              if o['name'] == 'test.outputs__outputs.zip')
            digest, size = zip_output['uri'].rsplit('/', 2)[-2:]
            # Match content, not an inferred run/shard directory convention.
            candidates = list(args.artifacts.glob(
                '**/' + label + '/**/test.outputs/outputs.zip'))
            matches = [p for p in candidates if p.stat().st_size == int(size)
                       and hashlib.sha256(p.read_bytes()).hexdigest() == digest]
            assert len(matches) == 1, (label, 'missing or ambiguous ZIP')
            archive = matches[0]
            action_dir = archive.parent.parent
            for output in outputs:
                filename = output['name'].replace('__', '/')
                path = action_dir / filename
                digest, size = output['uri'].rsplit('/', 2)[-2:]
                assert path.stat().st_size == int(size), str(path)
                assert hashlib.sha256(path.read_bytes()).hexdigest() == digest, str(path)
                verified += 1
            with zipfile.ZipFile(archive) as source:
                manifest = json.loads(source.read('manifest.json'))
                assert manifest['strategy'] == 'pct'
                assert manifest['seed'] in (1729, 1730)
                assert manifest['rounds'] == profile['rounds'] == 1
                assert manifest['shards'] == profile['shard_count']
                assert manifest['app_args'] == profile.get('app_args', [])
                assert manifest['framework'] == profile['framework']
                assert manifest['seed'] == 1728 + identity['run']
                assert manifest['shard'] == identity['shard'] - 1
                xml_cases = ET.parse(action_dir / 'test.xml').findall('.//testcase')
                assert [c.get('name') for c in xml_cases] == [
                    c['name'] for c in manifest['cases']]
                for case, xml_case in zip(manifest['cases'], xml_cases):
                    case = dict(case)
                    if profile['framework'] == 'doctest':
                        discovery = ET.fromstring(source.read('discovery.xml')).findall('TestCase')
                        declared = discovery[case['ordinal'] - 1]
                        assert declared.get('name') == case['name']
                        case['source_location'] = dict(filename=declared.get('filename'),
                                                       line=declared.get('line'))
                    code = case['exit_code']
                    status = ('pass' if code == 0 else 'reported_failure'
                              if code in (1, 3, 4) else 'infrastructure')
                    assert (xml_case.find('error') is not None) == (status == 'infrastructure')
                    assert (xml_case.find('failure') is not None) == (status == 'reported_failure')
                    assert xml_case.find('skipped') is None
                    log = source.read(f'case-{case["ordinal"]}.log')
                    if code == 0:
                        validate_pass(profile['framework'], source, case, log, profile)
                    if code in (1, 3, 4):
                        # Child signal/crash exits cannot establish target failure.
                        assert re.search(rb'LTest verified target failure: ' + str(code).encode(), log)
                        assert b'LTest infrastructure failure:' not in log
                    records.append(dict(profile=label, seed=manifest['seed'],
                                        shard=manifest['shard'], **case,
                                        category=status,
                                        artifact=str(archive.relative_to(args.artifacts))))
                actions.append(dict(profile=label, seed=manifest['seed'],
                                    shard=manifest['shard'], worker=manifest['worker'],
                                    cached=event['testResult'].get('cachedLocally', False)))
    assert records and actions, 'campaign has no completed case artifacts'
    def identity(label, seed, name, location):
        if 'native_case_locations' not in profiles[label]:
            location = None
        return (label, seed, name,
                (location['filename'], location['line']) if location else None)
    actual = Counter(identity(r['profile'], r['seed'], r['name'],
                              r.get('source_location')) for r in records)
    expected = Counter(identity(label, seed, name,
                                profiles[label]['native_case_locations'][index]
                                if 'native_case_locations' in profiles[label] else None)
                       for label in {r['profile'] for r in records}
                       for seed in (1729, 1730)
                       for index, name in enumerate(profiles[label]['native_case_names']))
    assert actual == expected, dict(missing=list((expected - actual).elements()),
                                    extra=list((actual - expected).elements()))
    expected_actions = Counter((label, seed, shard)
                               for label in {r['profile'] for r in records}
                               for seed in (1729, 1730)
                               for shard in range(profiles[label]['shard_count']))
    assert Counter((a['profile'], a['seed'], a['shard']) for a in actions) == expected_actions
    summary = dict(profiles=len({r['profile'] for r in records}),
                   actions=len(actions), verified_artifact_hashes=verified,
                   case_seed_attempts=len(records),
                   outcomes=dict(Counter(r['category'] for r in records)),
                   exit_codes=dict(Counter(r['exit_code'] for r in records)),
                   records=records, action_records=actions)
    args.output.write_text(json.dumps(summary, indent=2) + '\n')
    print({k: v for k, v in summary.items()
           if k not in ('records', 'action_records')})


if __name__ == '__main__':
    main()
