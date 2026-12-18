"""Recheck native reports, worker events and exact selected case identities."""

import argparse
import json
from pathlib import Path
import xml.etree.ElementTree as ET

from native_controls import check_report
from validation import check_boost_report, require
from metadata import load_profiles


def check_failure_diagnostics(directory, expected):
    markers = {stream: expected[stream + '_marker']
               for stream in ('stdout', 'stderr')
               if stream + '_marker' in expected}
    require(markers and all(marker and marker in (directory / (stream + '.log')).read_text()
                            for stream, marker in markers.items()),
            f'{directory}: missing native failure diagnostic')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--profiles', type=Path, required=True,
                        help='Project directory, projects root or JSON snapshot')
    parser.add_argument('--controls', type=Path, nargs='+', required=True)
    parser.add_argument('--evidence-root', type=Path, required=True)
    parser.add_argument('--alias', action='append', default=[])
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    args.evidence_root = args.evidence_root.resolve()
    aliases = dict(value.split('=', 1) for value in args.alias)
    groups = {}
    for controls in args.controls:
        for group in json.loads(controls.read_text()):
            groups[group['profile']['name']] = (controls.resolve().parent, group)
    profiles = load_profiles(args.profiles)
    require(profiles, 'no selected profiles')
    records = []
    for profile in profiles:
        label = profile['name']
        control_name = aliases.get(label, label)
        if control_name not in groups and label not in aliases:
            control_name = profile.get('native_control_group', label)
        directory, group = groups[control_name]
        for field in ('binary', 'discovery', 'framework'):
            require(profile[field] == group['profile'][field], f'{label}: mismatched {field}')
        require(profile.get('app_args', []) == group['profile'].get('app_args', []),
                f'{label}: application arguments changed')
        program = directory / group['profile']['name']
        declarations = []
        if profile['framework'] == 'doctest':
            declarations = ET.parse(program / 'discovery.txt').findall('TestCase')
        for index, name in enumerate(profile['native_case_names']):
            location = (profile['native_case_locations'][index]
                        if 'native_case_locations' in profile else None)
            if profile['framework'] in ('executable', 'catch2-v2'):
                candidates = group['cases']
            else:
                candidates = [c for c in group['cases'] if c['name'] == name]
                if location:
                    candidates = [c for c in candidates if dict(
                        filename=declarations[c['ordinal'] - 1].get('filename'),
                        line=declarations[c['ordinal'] - 1].get('line')) == location]
            require(len(candidates) == 1, f'{label}: expected one control for {name} at {location}')
            case = candidates[0]
            work = program / f'case-{case["ordinal"]}'
            known_failure = profile.get('native_known_failure')
            if known_failure:
                require(case['exit_code'] == known_failure['exit_code'] and not case['complete_report'],
                        f'{work}: native result differs from recorded failure')
                check_failure_diagnostics(work, known_failure)
                require(known_failure['diagnosis'], f'{label}: missing diagnosis')
                for reproduction in known_failure.get('reproductions', []):
                    trial = args.evidence_root / reproduction['directory']
                    require(int((trial / 'exit-code.txt').read_text()) == reproduction['exit_code'],
                            f'{trial}: reproduction exit code mismatch')
                    if reproduction['exit_code'] == 0:
                        require(all(marker.encode() in (trial / 'stdout.log').read_bytes()
                                    for marker in profile.get('completion_markers', [])),
                                f'{trial}: missing completion marker')
                    else:
                        check_failure_diagnostics(trial, reproduction)
            else:
                require(case['exit_code'] == 0 and case['complete_report'],
                        f'{work}: unsuccessful native execution')
                log = (work / 'stdout.log').read_bytes()
                require(check_report(profile['framework'], log, work / 'native.xml', case['name'],
                                     profile.get('upstream_cases', profile.get('upstream_case')),
                                     profile.get('completion_markers', []),
                                     (work / 'stderr.log').read_bytes()),
                        f'{work}: invalid native report')
                if profile.get('upstream_boost_cases'):
                    require(check_boost_report(log, profile['upstream_boost_cases']),
                            f'{work}: invalid Boost.Test report')
            events = (work / 'threads.events').read_bytes()
            require(events and events == b't' * case['pthread_creations'],
                    f'{work}: missing or inconsistent pthread events')
            if location:
                actual = [c for c in ET.parse(work / 'stdout.log').findall('.//TestCase')
                          if c.get('skipped') != 'true']
                require(len(actual) == 1 and dict(filename=actual[0].get('filename'),
                                                  line=actual[0].get('line')) == location,
                        f'{work}: doctest source location mismatch')
            records.append(dict(profile=profile['name'], name=name,
                                source_location=location,
                                complete_report=case['complete_report'],
                                exit_code=case['exit_code'],
                                status='known_native_failure' if known_failure else 'pass',
                                pthread_creations=len(events),
                                seconds=case['seconds'],
                                evidence=str(work.relative_to(args.evidence_root))))
        require(len(profile['native_case_names']) == profile['native_cases'],
                f'{label}: native case count mismatch')
    summary = dict(profiles=len(profiles), native_cases=len(records),
                   projects=len({p['repository'] for p in profiles}),
                   passing_native_cases=sum(r['status'] == 'pass' for r in records),
                   known_native_failures=sum(r['status'] != 'pass' for r in records),
                   records=records)
    args.output.write_text(json.dumps(summary, indent=2) + '\n')
    print({key: value for key, value in summary.items() if key != 'records'})


if __name__ == '__main__':
    main()
