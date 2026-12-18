"""Translate one Bazel BEP campaign and its local artifacts into Allure results.

No tests execute here. Missing or inconsistent evidence produces broken results,
never a passing test. Remote artifacts must first be downloaded by Bazel.
"""

from collections import Counter
import hashlib
import io
import json
from pathlib import Path
import re
from urllib.parse import unquote, urlparse
import uuid
import xml.etree.ElementTree as ET
import zipfile


def write_json(path, value):
    path.write_text(json.dumps(value, indent=2, ensure_ascii=True) + '\n')


class Artifacts:
    def __init__(self, root):
        self.root = Path(root)
        self.candidates = {}
        self.digests = {}

    def read(self, label, output):
        uri = urlparse(output['uri'])
        name = output['name'].replace('__', '/')
        target = self.root / label.removeprefix('//').replace(':', '/').lstrip('/')
        key = (label, name)
        if key not in self.candidates:
            self.candidates[key] = sorted(target.glob('**/' + name))
        candidates = self.candidates[key]
        if uri.scheme == 'bytestream':
            match = re.search(r'/blobs/([0-9a-f]{64})/(\d+)$', uri.path)
            if not match:
                raise ValueError('unsupported artifact URI: ' + output['uri'])
            digest, size = match.groups()
            for path in candidates:
                if not path.is_file() or path.stat().st_size != int(size):
                    continue
                if path not in self.digests:
                    self.digests[path] = hashlib.sha256(path.read_bytes()).hexdigest()
                if self.digests[path] == digest:
                    return path.read_bytes()
            raise ValueError('missing or mismatched artifact: ' + output['uri'])
        if uri.scheme == 'file':
            # File BEP paths may refer to the container that ran Bazel. Preserve
            # the exact run/shard/attempt suffix when resolving exported logs.
            original = unquote(uri.path)
            marker = '/testlogs/'
            if marker not in original:
                raise ValueError('file artifact is outside Bazel testlogs')
            path = self.root / original.rsplit(marker, 1)[1]
            if not path.resolve().is_relative_to(self.root.resolve()):
                raise ValueError('artifact escapes testlogs directory')
            return path.read_bytes()
        raise ValueError('unsupported artifact URI: ' + output['uri'])


class Writer:
    def __init__(self, directory, campaign, revision, repositories):
        self.directory = directory
        self.campaign = campaign
        self.revision = revision
        self.repositories = repositories
        self.counts = Counter()
        self.base_seeds = {}

    def attach(self, name, contents, media='text/plain'):
        extension = {'application/zip': '.zip', 'application/json': '.json',
                     'application/xml': '.xml'}.get(media, '.txt')
        source = hashlib.sha256(contents).hexdigest() + '-attachment' + extension
        path = self.directory / source
        if not path.exists():
            path.write_bytes(contents)
        return dict(name=name, source=source, type=media)

    def result(self, label, identity, name, ordinal, status, message='',
               trace='', manifest=None, attachments=(), start=0, duration=0,
               cached=False):
        manifest = manifest or {}
        package = label.split(':')[0]
        repository = self.repositories.get(label, package)
        identity_parts = [label, name, ordinal]
        if not manifest:
            # Without a manifest the seed is unknown. Keep incomplete shards
            # distinct rather than collapsing them into apparent retries.
            identity_parts += [identity.get('run', 1), identity.get('shard', 1)]
        full_name = json.dumps(identity_parts, ensure_ascii=True)
        case_id = hashlib.sha256(full_name.encode()).hexdigest()
        parameters = []
        values = dict(strategy=manifest.get('strategy', 'unknown'),
                      seed=manifest.get('seed', 'unknown'),
                      rounds=manifest.get('rounds', 'unknown'),
                      expected_failure=manifest.get('expected_failure', 0),
                      app_args=json.dumps(manifest.get('app_args', [])))
        excluded = dict(revision=self.revision, campaign=self.campaign,
                        configuration=identity.get('configuration', {}).get('id', ''),
                        worker=manifest.get('worker', 'unknown'),
                        shard=identity.get('shard', 1),
                        run=identity.get('run', 1),
                        attempt=identity.get('attempt', 1), cached=cached)
        if manifest.get('framework') == 'native':
            # Native controls have no LTest seed; keep repeated runs distinct.
            values['run'] = excluded.pop('run')
        for exclude, entries in ((False, values), (True, excluded)):
            parameters += [dict(name=key, value=str(value), excluded=exclude)
                           for key, value in entries.items()]
        history_id = hashlib.sha256(json.dumps([full_name, values],
                                               sort_keys=True).encode()).hexdigest()
        labels = dict(parentSuite=repository, suite=label,
                      subSuite=manifest.get('strategy', 'infrastructure'),
                      framework=manifest.get('framework', 'Bazel'),
                      host=manifest.get('worker', 'unknown'),
                      package=package, ltestOutcome=message or status)
        result_id = str(uuid.uuid4())
        result_attachments = []
        for index, attachment in enumerate(attachments):
            original = self.directory / attachment['source']
            source = f'{result_id}-{index}-attachment{original.suffix}'
            # Allure 3 consumes an attachment source once. Give each result its
            # own path while sharing the unchanged bytes in the import store.
            (self.directory / source).hardlink_to(original)
            result_attachments.append(dict(attachment, source=source))
        result = dict(uuid=result_id, name=name, fullName=full_name,
                      testCaseId=case_id, historyId=history_id, status=status,
                      stage='finished', start=start, stop=start + duration,
                      labels=[dict(name=k, value=v) for k, v in labels.items()],
                      parameters=parameters, attachments=result_attachments)
        if message or trace:
            result['statusDetails'] = dict(message=message, trace=trace)
        write_json(self.directory / (result_id + '-result.json'), result)
        self.counts[status] += 1


def repository_labels(projects):
    """Only use explicit project metadata; other targets group by package."""
    repositories = {}
    if projects:
        for path in sorted(Path(projects).glob('*/profiles.json')):
            for profile in json.loads(path.read_text()):
                repositories['//:' + profile['name'] + '_pct'] = profile['repository']
    return repositories


def publish_records(writer, label, identity, action, records):
    action_failed = action.get('status') != 'PASSED'
    if action_failed != any(r['status'] in ('failed', 'broken') for r in records):
        raise ValueError('Bazel action status and case results disagree')
    for record in records:
        writer.result(label, identity, **record)


def native_records(xml_cases, action, attachments, start, cached):
    if not xml_cases:
        raise ValueError('native JUnit report contains no test cases')
    records = []
    manifest = dict(strategy='native', framework='native', seed='not applicable',
                    rounds=1, app_args=[],
                    worker=action.get('executionInfo', {}).get('hostname', 'unknown'))
    for ordinal, test in enumerate(xml_cases, 1):
        if not test.get('name'):
            raise ValueError('native JUnit case has no name')
        status = ('broken' if test.find('error') is not None else
                  'failed' if test.find('failure') is not None else
                  'skipped' if test.find('skipped') is not None else 'passed')
        diagnostic = test.find('error' if status == 'broken' else 'failure')
        message = diagnostic.get('message', '') if diagnostic is not None else ''
        trace = ''.join(diagnostic.itertext()) if diagnostic is not None else ''
        milliseconds = max(0, round(float(test.get('time', '0')) * 1000))
        records.append(dict(name=test.get('name'), ordinal=ordinal, status=status,
                            message=message, trace=trace, manifest=manifest,
                            attachments=attachments, start=start,
                            duration=milliseconds, cached=cached))
        start += milliseconds
    return records


def convert_action(writer, artifacts, event, native=False):
    identity = event['id']['testResult']
    label = identity['label']
    action = event['testResult']
    start = int(action.get('testAttemptStartMillisEpoch', 0))
    duration = int(action.get('testAttemptDurationMillis', 0))
    cached = bool(action.get('cachedLocally') or
                  action.get('executionInfo', {}).get('cachedRemotely') or
                  'cache hit' in action.get('executionInfo', {}).get('strategy', ''))
    attachments = []
    outputs = {o['name']: o for o in action.get('testActionOutput', [])}
    loaded, errors = {}, []
    required = [('test.log', 'text/plain'), ('test.xml', 'application/xml')]
    if not native or 'test.outputs__outputs.zip' in outputs:
        required.append(('test.outputs__outputs.zip', 'application/zip'))
    for name, media in required:
        if name not in outputs:
            errors.append('missing ' + name)
            continue
        try:
            loaded[name] = artifacts.read(label, outputs[name])
            attachments.append(writer.attach(name, loaded[name], media))
        except (OSError, ValueError, KeyError) as error:
            errors.append(str(error))
    try:
        if errors:
            raise ValueError('; '.join(errors))
        if action.get('status') not in ('PASSED', 'FAILED'):
            raise ValueError('Bazel action did not complete: ' +
                             action.get('status', 'unknown'))
        root = ET.fromstring(loaded['test.xml'])
        xml_cases = list(root.iter('testcase'))
        if native:
            records = native_records(xml_cases, action, attachments, start, cached)
            publish_records(writer, label, identity, action, records)
            return
        with zipfile.ZipFile(io.BytesIO(loaded['test.outputs__outputs.zip'])) as archive:
            manifest_bytes = archive.read('manifest.json')
            manifest = json.loads(manifest_bytes)
            cases = manifest['cases']
            if manifest['shard'] != identity.get('shard', 1) - 1:
                raise ValueError('manifest and BEP shard disagree')
            if not 0 <= manifest['shard'] < manifest['shards']:
                raise ValueError('invalid shard count')
            if int(manifest['seed']) < 1 or int(manifest['rounds']) < 1:
                raise ValueError('invalid exploration seed or round count')
            ordinals = [c['ordinal'] for c in cases]
            if len(set(ordinals)) != len(ordinals):
                raise ValueError('duplicate case ordinal')
            if [c['name'] for c in cases] != [c.get('name') for c in xml_cases]:
                raise ValueError('JUnit cases and manifest disagree')
            attachments.append(writer.attach('manifest.json', manifest_bytes,
                                             'application/json'))
            for name in ('discovery.xml', 'discovery.txt'):
                if name in archive.namelist():
                    attachments.append(writer.attach(name, archive.read(name),
                        'application/xml' if name.endswith('.xml') else 'text/plain'))
            records = []
            for case, test in zip(cases, xml_cases):
                code = case['exit_code']
                status = ('passed' if code == 0 else 'failed'
                          if code in (1, 3, 4) else 'broken')
                expected = ('broken' if test.find('error') is not None else
                            'failed' if test.find('failure') is not None else
                            'skipped' if test.find('skipped') is not None else 'passed')
                if code == 0 and expected == 'skipped':
                    status = 'skipped'
                if status != expected:
                    raise ValueError('JUnit status and exit code disagree')
                ordinal = case['ordinal']
                if not isinstance(ordinal, int) or ordinal < 1:
                    raise ValueError('invalid case ordinal')
                if (ordinal - 1) % manifest['shards'] != manifest['shard']:
                    raise ValueError('case ordinal belongs to another shard')
                case_attachments = list(attachments)
                log_name = f'case-{ordinal}.log'
                log = archive.read(log_name)
                case_attachments.append(writer.attach('LTest log', log))
                for name in archive.namelist():
                    if (name.startswith(f'case-{ordinal}.') or
                            name.startswith(f'case-{ordinal}-')) and name != log_name:
                        media = 'application/xml' if name.endswith('.xml') else 'text/plain'
                        case_attachments.append(writer.attach(name, archive.read(name), media))
                message = {1: 'Assertion or output-oracle failure (LTest exit 1)',
                           3: 'Nonlinear history (LTest exit 3)',
                           4: 'Deadlock (LTest exit 4)'}.get(code, '')
                if status == 'broken':
                    message = f'Infrastructure or incomplete execution (LTest exit {code})'
                milliseconds = max(0, round(float(test.get('time', '0')) * 1000))
                records.append(dict(name=case['name'], ordinal=ordinal,
                    status=status, message=message,
                    trace=log.decode('utf-8', errors='backslashreplace')
                          if status in ('failed', 'broken') else '',
                    manifest=dict(manifest, expected_failure=case.get('expected_failure', 0)),
                    attachments=case_attachments,
                    start=start, duration=milliseconds, cached=cached))
                start += milliseconds
            # All shards and retries of a target use the same base seed.
            key = (label, identity.get('configuration', {}).get('id'))
            base = int(manifest['seed']) - identity.get('run', 1) + 1
            if base < 1 or writer.base_seeds.setdefault(key, base) != base:
                raise ValueError('inconsistent exploration seed across Bazel runs')
            # Validate the entire action before publishing any passing cases.
            publish_records(writer, label, identity, action, records)
    except (OSError, ValueError, KeyError, TypeError, OverflowError, ET.ParseError,
            zipfile.BadZipFile) as error:
        writer.result(label, identity, 'Bazel action / artifact collection', 0,
                      'broken', 'Infrastructure or incomplete evidence', str(error),
                      attachments=attachments, start=start, duration=duration,
                      cached=cached)


def convert(events, testlogs, output, revision='unspecified', projects=None,
            native_targets=()):
    records = [json.loads(line) for line in Path(events).read_text().splitlines()
               if line.strip()]
    starts = [e['started'] for e in records if 'started' in e]
    if len(starts) != 1 or not starts[0].get('uuid'):
        raise ValueError('expected exactly one Bazel invocation with a UUID')
    output = Path(output)
    output.mkdir(parents=True, exist_ok=False)
    campaign = starts[0]['uuid']
    writer = Writer(output, campaign, revision, repository_labels(projects))
    artifacts = Artifacts(testlogs)
    native_labels = set(native_targets)
    for event in records:
        if 'native' in event.get('completed', {}).get('tag', []):
            label = event.get('id', {}).get('targetCompleted', {}).get('label')
            if label:
                native_labels.add(label)
    seen, announced, labels = set(), {}, set()

    def action_key(identity):
        return json.dumps(identity, sort_keys=True)

    for event in records:
        for child in event.get('children', []):
            if 'testResult' in child:
                announced[action_key(child['testResult'])] = child['testResult']
        if 'testResult' in event:
            identity = event['id']['testResult']
            key = action_key(identity)
            if key in seen:
                raise ValueError('duplicate BEP test action: ' + key)
            seen.add(key)
            labels.add(identity['label'])
            convert_action(writer, artifacts, event,
                           native=identity['label'] in native_labels)
    for key, identity in announced.items():
        if key not in seen:
            writer.result(identity['label'], identity, 'Unfinished Bazel action',
                          0, 'broken', 'Bazel did not report a test result')
            labels.add(identity['label'])
    for event in records:
        label = event.get('id', {}).get('targetCompleted', {}).get('label')
        if (label and not event.get('completed', {}).get('success', False)
                and label not in labels):
            writer.result(label, {}, 'Build / test setup', 0, 'broken',
                          'Bazel could not build or prepare this target',
                          event.get('completed', {}).get('failureDetail', {}).get('message', ''))
            labels.add(label)
    finished = [e['finished'] for e in records if 'finished' in e]
    exit_code = finished[-1].get('exitCode', {}).get('code', 0) if finished else None
    if (not finished or not writer.counts or
            (exit_code and not writer.counts['failed'] and not writer.counts['broken'])):
        writer.result('//:campaign', {}, 'Campaign completion', 0, 'broken',
                      'Campaign incomplete or no test results',
                      json.dumps(finished[-1] if finished else {}))
    summary = dict(invocation=campaign, revision=revision, actions=len(seen),
                   outcomes=dict(writer.counts), bazel_exit_code=exit_code,
                   native_targets=sorted(native_labels))
    write_json(output / 'executor.json', dict(name='Bazel / Buildfarm', type='local',
                                            buildName=campaign))
    return summary
