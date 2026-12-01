"""Recheck native reports, worker events and exact selected case identities."""

import argparse
import json
from pathlib import Path
import xml.etree.ElementTree as ET

from native_controls import check_boost_report, check_report
from metadata import load_profiles


def check_failure_diagnostics(directory, expected):
    markers = {stream: expected[stream + '_marker']
               for stream in ('stdout', 'stderr')
               if stream + '_marker' in expected}
    assert markers and all(marker and marker in (directory / (stream + '.log')).read_text()
                           for stream, marker in markers.items())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--profiles', type=Path, required=True,
                        help='Project directory, projects root or JSON snapshot')
    parser.add_argument('--controls', type=Path, nargs='+', required=True)
    parser.add_argument('--evidence-root', type=Path, required=True)
    parser.add_argument('--alias', action='append', default=[])
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    aliases = dict(value.split('=', 1) for value in args.alias)
    groups = {}
    for controls in args.controls:
        for group in json.loads(controls.read_text()):
            groups[group['profile']['name']] = (controls.parent, group)
    profiles = load_profiles(args.profiles)
    records = []
    for profile in profiles:
        control_name = profile.get('native_control_group',
                                   aliases.get(profile['name'], profile['name']))
        directory, group = groups[control_name]
        for field in ('binary', 'discovery', 'framework'):
            assert profile[field] == group['profile'][field], (profile['name'], field)
        assert profile.get('app_args', []) == group['profile'].get('app_args', [])
        program = directory / group['profile']['name']
        declarations = []
        if profile['framework'] == 'doctest':
            declarations = ET.parse(program / 'discovery.txt').findall('TestCase')
        for index, name in enumerate(profile['native_case_names']):
            location = (profile['native_case_locations'][index]
                        if 'native_case_locations' in profile else None)
            if profile['framework'] in ('executable', 'catch2-v2'):
                assert len(group['cases']) == 1
                candidates = group['cases']
            else:
                candidates = [c for c in group['cases'] if c['name'] == name]
                if location:
                    candidates = [c for c in candidates if dict(
                        filename=declarations[c['ordinal'] - 1].get('filename'),
                        line=declarations[c['ordinal'] - 1].get('line')) == location]
            assert len(candidates) == 1, (profile['name'], name, location)
            case = candidates[0]
            work = program / f'case-{case["ordinal"]}'
            known_failure = profile.get('native_known_failure')
            if known_failure:
                assert case['exit_code'] == known_failure['exit_code']
                assert not case['complete_report']
                check_failure_diagnostics(work, known_failure)
                assert known_failure['diagnosis']
                for reproduction in known_failure.get('reproductions', []):
                    trial = args.evidence_root / reproduction['directory']
                    assert int((trial / 'exit-code.txt').read_text()) == reproduction['exit_code']
                    if reproduction['exit_code'] == 0:
                        assert all(marker.encode() in (trial / 'stdout.log').read_bytes()
                                   for marker in profile.get('completion_markers', []))
                    else:
                        check_failure_diagnostics(trial, reproduction)
            else:
                assert case['exit_code'] == 0 and case['complete_report']
                assert check_report(profile['framework'], (work / 'stdout.log').read_bytes(),
                                    work / 'native.xml', case['name'],
                                    profile.get('upstream_cases', profile.get('upstream_case')),
                                    profile.get('completion_markers', []),
                                    (work / 'stderr.log').read_bytes())
                if profile.get('upstream_boost_cases'):
                    assert check_boost_report((work / 'stdout.log').read_bytes(),
                                              profile['upstream_boost_cases'])
            events = (work / 'threads.events').read_bytes()
            assert events and events == b't' * case['pthread_creations']
            if location:
                actual = [c for c in ET.parse(work / 'stdout.log').findall('.//TestCase')
                          if c.get('skipped') != 'true']
                assert len(actual) == 1
                assert dict(filename=actual[0].get('filename'),
                            line=actual[0].get('line')) == location
            records.append(dict(profile=profile['name'], name=name,
                                source_location=location,
                                complete_report=case['complete_report'],
                                exit_code=case['exit_code'],
                                status='known_native_failure' if known_failure else 'pass',
                                pthread_creations=len(events),
                                seconds=case['seconds'],
                                evidence=str(work.relative_to(args.evidence_root))))
        assert len(profile['native_case_names']) == profile['native_cases']
    summary = dict(profiles=len(profiles), native_cases=len(records),
                   projects=len({p['repository'] for p in profiles}),
                   passing_native_cases=sum(r['status'] == 'pass' for r in records),
                   known_native_failures=sum(r['status'] != 'pass' for r in records),
                   records=records)
    args.output.write_text(json.dumps(summary, indent=2) + '\n')
    print({key: value for key, value in summary.items() if key != 'records'})


if __name__ == '__main__':
    main()
