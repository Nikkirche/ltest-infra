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
import xml.etree.ElementTree as ET
import zipfile

from metadata import load_profiles
from validation import require, validate_pass, verify_runtime


def completed_actions(events):
    finished = []
    failed = False
    seen, announced = set(), set()
    for line in events.read_text().splitlines():
        event = json.loads(line)
        if 'finished' in event:
            finished.append(event['finished']['exitCode'].get('code', 0))
        for child in event.get('children', []):
            if 'testResult' in child:
                announced.add(json.dumps(child['testResult'], sort_keys=True))
        if 'testResult' not in event:
            continue
        identity = event['id']['testResult']
        key = json.dumps(identity, sort_keys=True)
        require(key not in seen and identity.get('attempt', 1) == 1,
                f'{events}: duplicate action or retry: {identity}')
        seen.add(key)
        action = event['testResult']
        require(action['status'] in ('PASSED', 'FAILED'), f'{identity}: incomplete action')
        failed |= action['status'] == 'FAILED'
        yield identity, action
    require(seen and announced <= seen, f'{events}: missing test results')
    require(finished == [3 if failed else 0], f'{events}: missing or inconsistent Bazel exit: {finished}')


def verified_archive(artifacts, label, outputs):
    names = {o['name'] for o in outputs}
    require({'test.outputs__outputs.zip', 'test.xml', 'test.log'} <= names,
            f'{label}: missing required action outputs')
    zip_output = next(o for o in outputs if o['name'] == 'test.outputs__outputs.zip')
    digest, size = zip_output['uri'].rsplit('/', 2)[-2:]
    # Match content, not an inferred run/shard directory convention.
    candidates = artifacts.glob('**/' + label + '/**/test.outputs/outputs.zip')
    matches = [p for p in candidates if p.stat().st_size == int(size)
               and hashlib.sha256(p.read_bytes()).hexdigest() == digest]
    require(len(matches) == 1, f'{label}: missing or ambiguous ZIP')
    archive = matches[0]
    for output in outputs:
        path = archive.parent.parent / output['name'].replace('__', '/')
        digest, size = output['uri'].rsplit('/', 2)[-2:]
        require(path.stat().st_size == int(size) and hashlib.sha256(path.read_bytes()).hexdigest() == digest,
                f'{path}: artifact size or digest mismatch')
    return archive


def audit_case(source, manifest, profile, case, xml_case):
    ordinal = case['ordinal']
    name = case['name']
    require(ordinal > 0 and (ordinal - 1) % manifest['shards'] == manifest['shard'],
            f'{name}: incorrect case ordinal or shard')
    if profile['framework'] == 'doctest':
        discovery = ET.fromstring(source.read('discovery.xml')).findall('TestCase')
        declared = discovery[ordinal - 1]
        require(declared.get('name') == name, f'{name}: discovery mismatch')
        case['source_location'] = dict(filename=declared.get('filename'), line=declared.get('line'))
    code = case['exit_code']
    status = ('pass' if code == 0 else 'reported_failure' if code in (1, 3, 4) else 'infrastructure')
    require((xml_case.find('error') is not None) == (status == 'infrastructure')
            and (xml_case.find('failure') is not None) == (status == 'reported_failure')
            and xml_case.find('skipped') is None, f'{name}: inconsistent or skipped JUnit result')
    log = source.read(f'case-{ordinal}.log')
    verify_runtime(log, manifest['strategy'], manifest['seed'], code)
    if code == 0:
        skipped = validate_pass(
            profile['framework'], name, log, manifest['rounds'], location=case.get('source_location'),
            gtest_xml=source.read(f'case-{ordinal}.xml') if profile['framework'] == 'gtest' else None,
            completion_markers=profile.get('completion_markers', []),
            upstream_cases=profile.get('upstream_cases', [profile.get('upstream_case')]),
            upstream_boost_cases=profile.get('upstream_boost_cases', []))
        require(not skipped, f'{name}: skipped case')
    return status


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--events', type=Path, nargs='+', required=True)
    parser.add_argument('--artifacts', type=Path, required=True)
    parser.add_argument('--profiles', type=Path, required=True,
                        help='Project directory, projects root or JSON snapshot')
    parser.add_argument('--target', action='append', help='Limit expected coverage to these //:name_pct labels')
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    profiles = {p['name'] + '_pct': p for p in load_profiles(args.profiles)}
    if args.target:
        selected = {name.removeprefix('//:') for name in args.target}
        require(selected <= profiles.keys(), f'unknown profiles: {selected - profiles.keys()}')
        profiles = {name: profiles[name] for name in selected}
    records, actions, verified = [], [], 0
    for events in args.events:
        for identity, action in completed_actions(events):
            label = identity['label'].removeprefix('//:')
            require(label in profiles, f'{label}: unexpected profile')
            profile = profiles[label]
            outputs = action['testActionOutput']
            archive = verified_archive(args.artifacts, label, outputs)
            verified += len(outputs)
            with zipfile.ZipFile(archive) as source:
                manifest = json.loads(source.read('manifest.json'))
                require(manifest['strategy'] == 'pct' and manifest['seed'] in (1729, 1730)
                        and manifest['rounds'] == profile['rounds'] == 1
                        and manifest['shards'] == profile['shard_count']
                        and manifest['app_args'] == profile.get('app_args', [])
                        and manifest['framework'] == profile['framework']
                        and manifest['seed'] == 1728 + identity['run']
                        and manifest['shard'] == identity['shard'] - 1,
                        f'{identity}: manifest settings mismatch')
                xml_cases = ET.parse(archive.parent.parent / 'test.xml').findall('.//testcase')
                cases = manifest['cases']
                ordinals = range(manifest['shard'] + 1, len(profile['native_case_names']) + 1,
                                 manifest['shards'])
                require([c['ordinal'] for c in cases] == list(ordinals),
                        f'{identity}: missing or duplicate case ordinals')
                require([c.get('name') for c in xml_cases] == [c['name'] for c in cases],
                        f'{identity}: JUnit and manifest cases differ')
                require((action['status'] == 'FAILED') == any(c['exit_code'] for c in cases),
                        f'{identity}: Bazel and manifest statuses disagree')
                for case, xml_case in zip(cases, xml_cases):
                    status = audit_case(source, manifest, profile, case, xml_case)
                    records.append(dict(profile=label, seed=manifest['seed'],
                                        shard=manifest['shard'], **case,
                                        category=status,
                                        artifact=str(archive.relative_to(args.artifacts))))
                actions.append(dict(profile=label, seed=manifest['seed'],
                                    shard=manifest['shard'], worker=manifest['worker'],
                                    cached=action.get('cachedLocally', False)))
    require(records and actions, 'campaign has no completed case artifacts')
    missing = profiles.keys() - {action['profile'] for action in actions}
    require(not missing, f'missing campaign profiles: {sorted(missing)}')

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
                       for label in profiles
                       for seed in (1729, 1730)
                       for index, name in enumerate(profiles[label]['native_case_names']))
    require(actual == expected, dict(missing=list((expected - actual).elements()),
                                     extra=list((actual - expected).elements())))
    expected_actions = Counter((label, seed, shard)
                               for label in profiles
                               for seed in (1729, 1730)
                               for shard in range(profiles[label]['shard_count']))
    require(Counter((a['profile'], a['seed'], a['shard']) for a in actions) == expected_actions,
            'missing or duplicate shard actions')
    summary = dict(profiles=len(profiles),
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
