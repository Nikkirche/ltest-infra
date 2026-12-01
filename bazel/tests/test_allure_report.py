"""Check campaign identity, evidence integrity and Allure failure classification."""

import hashlib
import importlib.util
import json
from pathlib import Path
import tempfile
from types import SimpleNamespace
import unittest
from unittest.mock import patch
import xml.etree.ElementTree as ET
import zipfile
import subprocess
import sys


spec = importlib.util.spec_from_file_location(
    'allure_import', Path(__file__).parents[1] / 'reporting/import_results.py')
report = importlib.util.module_from_spec(spec)
spec.loader.exec_module(report)
sys.path.insert(0, str(Path(__file__).parents[1] / 'reporting'))
try:
    import report as report_cli
finally:
    sys.path.pop(0)


class AllureImportTest(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory()
        self.addCleanup(self.temporary.cleanup)
        self.root = Path(self.temporary.name)
        self.logs = self.root / 'testlogs'
        self.events = [dict(started=dict(uuid='campaign-one'))]

    def action(self, codes=(0,), seed=1729, run=1, shard=1, attempt=1,
               names=None, file_uris=False, cached=False, label='//:sample_pct'):
        identity = dict(label=label, run=run, shard=shard, attempt=attempt,
                        configuration=dict(id='toolchain-configuration'))
        action_dir = (self.logs / label.removeprefix('//').replace(':', '/').lstrip('/') /
                      f'shard_{shard}_of_2_run_{run}_of_2' / f'attempt_{attempt}')
        action_dir.mkdir(parents=True)
        output = action_dir / 'test.outputs/outputs.zip'
        output.parent.mkdir()
        suite = ET.Element('testsuite')
        manifest = dict(worker='worker-one', framework='doctest', strategy='pct',
                        seed=seed, rounds=10, shard=shard - 1, shards=2,
                        app_args=['argument with spaces'], cases=[])
        with zipfile.ZipFile(output, 'w') as archive:
            for index, code in enumerate(codes, 1):
                name = names[index - 1] if names else f'case-{index}'
                ordinal = (index - 1) * 2 + shard
                case = ET.SubElement(suite, 'testcase', name=name, time='0.1')
                if code:
                    ET.SubElement(case, 'failure' if code in (1, 3, 4) else 'error')
                manifest['cases'].append(dict(name=name, ordinal=ordinal, exit_code=code))
                archive.writestr(f'case-{ordinal}.log', b'raw replay log \xff\n')
            archive.writestr('manifest.json', json.dumps(manifest))
            archive.writestr('discovery.xml', '<doctest/>')
        ET.ElementTree(suite).write(action_dir / 'test.xml')
        (action_dir / 'test.log').write_text('Bazel test log\n')
        outputs = []
        for name in ('test.log', 'test.xml', 'test.outputs/outputs.zip'):
            path = action_dir / name
            contents = path.read_bytes()
            uri = ('file:///old/container/testlogs/' +
                   str(path.relative_to(self.logs)) if file_uris else
                   'bytestream://unused:8980/shard/blobs/' +
                   hashlib.sha256(contents).hexdigest() + '/' + str(len(contents)))
            outputs.append(dict(name=name.replace('/', '__'), uri=uri))
        event = dict(id=dict(testResult=identity), testResult=dict(
            status='FAILED' if any(codes) else 'PASSED', testActionOutput=outputs,
            testAttemptStartMillisEpoch='1000', testAttemptDurationMillis='1000',
            executionInfo=dict(cachedRemotely=cached)))
        self.events.append(event)
        return event, action_dir

    def convert(self, revision='revision-one', finished=True, native_targets=()):
        events = self.root / 'events.json'
        records = self.events + ([dict(finished=dict(exitCode=dict(code=0)))]
                                 if finished else [])
        events.write_text('\n'.join(json.dumps(e) for e in records))
        directory = self.root / ('allure-' + str(len(list(self.root.glob('allure-*')))))
        summary = report.convert(events, self.logs, directory, revision,
                                 native_targets=native_targets)
        results = [json.loads(p.read_text()) for p in directory.glob('*-result.json')]
        return summary, results, directory

    def test_exit_codes_keep_target_failures_separate_from_infrastructure(self):
        self.action(codes=(0, 1, 2, 3, 4, -11, 124))
        summary, results, directory = self.convert()
        self.assertEqual(summary['outcomes'], dict(passed=1, failed=3, broken=3))
        self.assertEqual(len(results), 7)
        logs = [a for r in results for a in r['attachments'] if a['name'] == 'LTest log']
        self.assertTrue(all((directory / a['source']).read_bytes() ==
                            b'raw replay log \xff\n' for a in logs))
        for result in results:
            if result['status'] in ('failed', 'broken'):
                self.assertIn(r'\xff', result['statusDetails']['trace'])

    def test_seeds_and_duplicate_names_remain_distinct_and_history_is_stable(self):
        self.action(codes=(0, 0), names=('duplicate', 'duplicate'))
        self.action(codes=(0, 0), names=('duplicate', 'duplicate'), seed=1730, run=2)
        _, first, _ = self.convert()
        self.assertEqual(len({r['historyId'] for r in first}), 4)
        self.assertEqual(len({r['testCaseId'] for r in first}), 2)
        self.events[0]['started']['uuid'] = 'campaign-two'
        _, second, _ = self.convert(revision='revision-two')
        self.assertEqual({r['historyId'] for r in first}, {r['historyId'] for r in second})
        self.assertTrue(all(p['excluded'] for r in second for p in r['parameters']
                            if p['name'] in ('revision', 'campaign', 'worker', 'shard')))

    def test_shared_attachments_have_a_distinct_source_for_every_result(self):
        self.action(codes=(0, 0))
        self.action(codes=(0, 0), seed=1730, run=2)
        _, results, directory = self.convert()
        attachments = [a for result in results for a in result['attachments']]
        self.assertEqual(len({a['source'] for a in attachments}), len(attachments))
        shared_logs = [directory / a['source'] for a in attachments
                       if a['name'] == 'test.log']
        self.assertEqual(len(shared_logs), 4)
        self.assertTrue(all(path.read_bytes() == b'Bazel test log\n'
                            for path in shared_logs))

    def test_cache_policy_configuration_checksum_does_not_split_history(self):
        event, _ = self.action()
        _, before, _ = self.convert()
        event['id']['testResult']['configuration']['id'] = 'resumed-cache-policy'
        event['testResult']['cachedLocally'] = True
        _, after, _ = self.convert()
        self.assertEqual(before[0]['historyId'], after[0]['historyId'])
        self.assertIn(dict(name='configuration', value='resumed-cache-policy',
                           excluded=True), after[0]['parameters'])

    def test_missing_or_corrupt_artifact_cannot_produce_a_pass(self):
        _, action_dir = self.action()
        log = action_dir / 'test.log'
        log.write_text('a different campaign\n')
        summary, results, _ = self.convert()
        self.assertEqual(summary['outcomes'], dict(broken=1))
        self.assertIn('mismatched artifact', results[0]['statusDetails']['trace'])
        log.unlink()
        summary, _, _ = self.convert()
        self.assertEqual(summary['outcomes'], dict(broken=1))

    def test_file_artifacts_relocate_using_exact_attempt_path(self):
        self.action(file_uris=True, attempt=2, label='//tests/rust:example')
        summary, _, _ = self.convert()
        self.assertEqual(summary['outcomes'], dict(passed=1))

    def test_cached_results_are_visible_as_cached(self):
        self.action(cached=True)
        _, results, _ = self.convert()
        self.assertIn(dict(name='cached', value='True', excluded=True),
                      results[0]['parameters'])

    def test_timeout_and_incomplete_campaign_are_broken(self):
        event, _ = self.action()
        event['testResult']['status'] = 'TIMEOUT'
        summary, _, _ = self.convert(finished=False)
        self.assertEqual(summary['outcomes'], dict(broken=2))

    def test_announced_action_without_result_and_build_failure_are_visible(self):
        identity = dict(label='//:never_finished', run=1, shard=1, attempt=1)
        self.events.append(dict(children=[dict(testResult=identity)]))
        # Protobuf JSON omits a false success field on failed builds.
        self.events.append(dict(id=dict(targetCompleted=dict(label='//:compile_failed')),
                                completed={}))
        summary, _, _ = self.convert()
        self.assertEqual(summary['outcomes'], dict(broken=2))

    def test_empty_campaign_cannot_produce_a_green_report(self):
        summary, _, _ = self.convert()
        self.assertEqual(summary['outcomes'], dict(broken=1))

    def test_empty_successful_shard_does_not_create_a_fictitious_case(self):
        self.action(codes=())
        self.action(seed=1730, run=2)
        summary, _, _ = self.convert()
        self.assertEqual(summary['outcomes'], dict(passed=1))
        self.assertEqual(summary['actions'], 2)

    def test_discovery_error_without_manifest_is_broken(self):
        event, _ = self.action()
        event['testResult']['testActionOutput'] = event['testResult']['testActionOutput'][:2]
        event['testResult']['status'] = 'FAILED'
        summary, _, _ = self.convert()
        self.assertEqual(summary['outcomes'], dict(broken=1))

    def test_conflicting_junit_and_manifest_reject_the_entire_action(self):
        event, action_dir = self.action(codes=(0, 1), file_uris=True)
        root = ET.parse(action_dir / 'test.xml')
        test = root.find('testcase/failure/..')
        test.remove(test.find('failure'))
        root.write(action_dir / 'test.xml')
        summary, _, _ = self.convert()
        self.assertEqual(summary['outcomes'], dict(broken=1))

    def test_duplicate_action_is_an_import_error(self):
        event, _ = self.action()
        self.events.append(event)
        with self.assertRaisesRegex(ValueError, 'duplicate BEP'):
            self.convert()

    def test_incomplete_shards_are_not_collapsed_into_retries(self):
        for shard in (1, 2):
            event, _ = self.action(shard=shard)
            event['testResult']['testActionOutput'] = []
        summary, results, _ = self.convert()
        self.assertEqual(summary['outcomes'], dict(broken=2))
        self.assertEqual(len({r['fullName'] for r in results}), 2)

    def native_action(self, **kwargs):
        event, directory = self.action(**kwargs)
        event['testResult']['testActionOutput'] = event['testResult']['testActionOutput'][:2]
        identity = event['id']['testResult']
        self.events.append(dict(id=dict(targetCompleted=dict(label=identity['label'])),
                                completed=dict(success=True, tag=['native'])))
        return event, directory

    def test_tagged_native_controls_do_not_require_ltest_manifests(self):
        self.native_action()
        summary, results, _ = self.convert()
        self.assertEqual(summary['outcomes'], dict(passed=1))
        self.assertIn(dict(name='framework', value='native'), results[0]['labels'])
        self.assertIn(dict(name='seed', value='not applicable', excluded=False),
                      results[0]['parameters'])

    def test_native_repeated_runs_remain_distinct(self):
        self.native_action(run=1)
        self.native_action(run=2)
        summary, results, _ = self.convert()
        self.assertEqual(summary['outcomes'], dict(passed=2))
        self.assertEqual(len({r['historyId'] for r in results}), 2)
        self.assertTrue(all(not p['excluded'] for r in results
                            for p in r['parameters'] if p['name'] == 'run'))

    def test_native_optional_archives_are_verified_and_retained(self):
        event, directory = self.native_action(file_uris=True)
        archive = directory / 'test.outputs/outputs.zip'
        with zipfile.ZipFile(archive, 'w') as output:
            output.writestr('native-evidence.txt', 'native control output\n')
        event['testResult']['testActionOutput'].append(dict(
            name='test.outputs__outputs.zip',
            uri='file:///old/container/testlogs/' +
                str(archive.relative_to(self.logs))))
        summary, results, output = self.convert()
        self.assertEqual(summary['outcomes'], dict(passed=1))
        attachments = [a for a in results[0]['attachments']
                       if a['type'] == 'application/zip']
        self.assertEqual(len(attachments), 1)
        self.assertEqual((output / attachments[0]['source']).read_bytes(),
                         archive.read_bytes())
        archive.unlink()
        summary, _, _ = self.convert()
        self.assertEqual(summary['outcomes'], dict(broken=1))

    def test_historical_native_labels_must_be_explicit(self):
        event, _ = self.action()
        event['testResult']['testActionOutput'] = event['testResult']['testActionOutput'][:2]
        summary, _, _ = self.convert()
        self.assertEqual(summary['outcomes'], dict(broken=1))
        summary, _, _ = self.convert(native_targets=['//:sample_pct'])
        self.assertEqual(summary['outcomes'], dict(passed=1))

    def test_native_junit_failures_and_errors_preserve_classification(self):
        self.native_action(codes=(1, 2))
        summary, _, _ = self.convert()
        self.assertEqual(summary['outcomes'], dict(failed=1, broken=1))

    def test_native_timeouts_are_broken(self):
        event, _ = self.native_action()
        event['testResult']['status'] = 'TIMEOUT'
        summary, _, _ = self.convert()
        self.assertEqual(summary['outcomes'], dict(broken=1))

    def test_native_empty_reports_and_inconsistent_status_cannot_pass(self):
        event, directory = self.native_action(codes=(), file_uris=True)
        summary, _, _ = self.convert()
        self.assertEqual(summary['outcomes'], dict(broken=1))
        ET.ElementTree(ET.fromstring('<testsuite><testcase name="one"/></testsuite>')).write(
            directory / 'test.xml')
        event['testResult']['status'] = 'FAILED'
        summary, _, _ = self.convert()
        self.assertEqual(summary['outcomes'], dict(broken=1))

    def test_report_publication_history_and_duplicate_imports(self):
        self.action()
        self.convert()
        args = SimpleNamespace(store=self.root / 'store', name='first',
                               events=self.root / 'events.json', testlogs=self.logs,
                               revision='rev', projects=None,
                               base_url='http://localhost:8081')

        def render(command, **kwargs):
            config = json.loads(Path(command[-1]).read_text())
            output = Path(config['output'])
            output.mkdir()
            (output / 'index.html').write_text('report')
            # Allure's own summary is also reachable through latest/summary.json.
            (output / 'summary.json').write_text('{"reportName": "report"}')
            with Path(config['historyPath']).open('a') as history:
                history.write('{}\n')

        with patch.object(report_cli.subprocess, 'run', side_effect=render):
            report_cli.generate(args)
            self.events[0]['started']['uuid'] = 'campaign-two'
            self.convert()
            args.name = 'second'
            report_cli.generate(args)
            history = (args.store / 'history.jsonl').read_bytes()
            self.assertEqual(len(history.splitlines()), 2)
            self.assertEqual((args.store / 'latest').readlink(), Path('second/report'))
            args.name = 'duplicate'
            with self.assertRaisesRegex(ValueError, 'already imported'):
                report_cli.generate(args)
            self.assertEqual((args.store / 'history.jsonl').read_bytes(), history)
            self.assertFalse((args.store / 'duplicate').exists())
        self.events[0]['started']['uuid'] = 'campaign-three'
        self.convert()
        args.name = 'failed-render'
        with patch.object(report_cli.subprocess, 'run',
                          side_effect=subprocess.CalledProcessError(1, 'allure')):
            with self.assertRaises(subprocess.CalledProcessError):
                report_cli.generate(args)
        self.assertEqual((args.store / 'history.jsonl').read_bytes(), history)
        self.assertEqual((args.store / 'latest').readlink(), Path('second/report'))
        self.assertFalse((args.store / 'failed-render').exists())


if __name__ == '__main__':
    unittest.main()
