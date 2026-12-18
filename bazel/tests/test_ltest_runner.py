import contextlib
import importlib.util
import io
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch
import xml.etree.ElementTree as ET

spec = importlib.util.spec_from_file_location(
    "runner", Path(__file__).parents[1] / "ltest_runner.py")
runner = importlib.util.module_from_spec(spec)
spec.loader.exec_module(runner)


class AdapterTest(unittest.TestCase):
    def invoke(self, query, code=0, shard=0, shards=1, run=1, options=(), gtest_count=1,
               log="log\n"):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            environment = dict(
                TEST_UNDECLARED_OUTPUTS_DIR=str(root / "outputs"),
                XML_OUTPUT_FILE=str(root / "test.xml"),
                TEST_SHARD_STATUS_FILE=str(root / "shard-status"),
                TEST_INFRASTRUCTURE_FAILURE_FILE=str(root / "infra"),
                TEST_SHARD_INDEX=str(shard), TEST_TOTAL_SHARDS=str(shards),
                TEST_RANDOM_SEED=str(run),
                GTEST_TOTAL_SHARDS="99", GTEST_SHARD_INDEX="98",
                BAZEL_TEST="1",
            )
            def execute_test(command, **kwargs):
                rounds = int(command[command.index('--rounds') + 1])
                header = f"strategy = pct\nseed = {1728 + run}\n"
                kwargs['stdout'].buffer.write(header.encode())
                if isinstance(log, bytes):
                    kwargs['stdout'].buffer.write(log)
                else:
                    kwargs['stdout'].write(log)
                if '--reporters=xml' in command and code == 0:
                    index = int(next(a.split('=', 1)[1] for a in command
                                     if a.startswith('--first='))) - 1
                    xml = ET.Element('doctest')
                    case = ET.fromstring(query).findall('TestCase')[index]
                    xml.append(case)
                    ET.SubElement(case, 'OverallResultsAsserts', test_case_success='true')
                    ET.SubElement(xml, 'OverallResultsAsserts', failures='0')
                    kwargs['stdout'].write(ET.tostring(xml, encoding='unicode') * rounds)
                if '--disable-prompt' in command:
                    kwargs['stdout'].write('All selected tests passed.\n' * rounds)
                if '--tap' in command:
                    for _ in range(rounds):
                        kwargs['stdout'].write('1..' + str(gtest_count) + '\n')
                        for index in range(gtest_count):
                            kwargs['stdout'].write('ok ' + str(index + 1) + ' - ' + command[-1] + '\n')
                report = next((a.split('xml:', 1)[1] for a in command
                               if a.startswith('--gtest_output=xml:')), None)
                if report:
                    selected = next(a.split('=', 1)[1] for a in command
                                    if a.startswith('--gtest_filter='))
                    kwargs['stdout'].write((f'[ RUN      ] {selected}\n'
                                            f'[       OK ] {selected}\n') * rounds)
                    group, name = selected.rsplit('.', 1)
                    xml = ET.Element('testsuites')
                    for _ in range(gtest_count):
                        ET.SubElement(xml, 'testcase', classname=group, name=name, status='run')
                    ET.ElementTree(xml).write(report)
                if '--reporter=xml' in command:
                    index = int(next(a.split('=', 1)[1] for a in command
                                     if a.startswith('--shard-index=')))
                    name = ET.fromstring(query).findall('TestCase')[index].findtext('Name')
                    xml = ET.Element('Catch2TestRun')
                    ET.SubElement(xml, 'OverallResults', failures='0')
                    for _ in range(gtest_count):
                        ET.SubElement(xml, 'TestCase', name=name.strip(" \t\r\n"))
                    kwargs['stdout'].write(ET.tostring(xml, encoding='unicode') * rounds)
                if code in (1, 3, 4):
                    kwargs['stdout'].write(f'LTest verified target failure: {code}\n')
                elif code == 0 and '--expect_failure' not in command:
                    kwargs['stdout'].write('\nsuccess!\n')
                return subprocess.CompletedProcess(command, code, 'log', '')
            with patch.dict(os.environ, environment), patch.object(
                sys, "argv", ["runner", "binary", "native", "preload.so",
                              "--strategy=pct", *options]
            ), patch.object(runner.subprocess, "check_output",
                            side_effect=query if isinstance(query, Exception) else None,
                            return_value=query
            ) as discovery, patch.object(
                runner.subprocess, "run",
                side_effect=execute_test
            ) as execute, contextlib.redirect_stdout(io.StringIO()), \
                    contextlib.redirect_stderr(io.StringIO()):
                result = runner.main()
            self.discovery_calls = discovery.call_args_list
            report = ET.parse(root / "test.xml").getroot()
            manifest_path = root / "outputs/manifest.json"
            manifest = json.loads(manifest_path.read_text()) if manifest_path.exists() else None
            self.raw_logs = [path.read_bytes() for path in
                             sorted((root / "outputs").glob("case-*.log"))]
            self.assertTrue((root / "shard-status").exists())
            return result, report, manifest, execute.call_args_list, (root / "infra").exists()

    def test_non_utf8_output_preserves_raw_bytes_and_exit_classification(self):
        raw = b"invalid UTF-8 vector: \xff\x80\n"
        for code in (0, 1, 2, 3, 4, -11):
            with self.subTest(code=code):
                result, report, manifest, _, infra = self.invoke(
                    "", code=code, options=["--framework=executable"], log=raw)
                is_infra = code not in (0, 1, 3, 4)
                self.assertEqual(result, 2 if is_infra else int(code != 0))
                self.assertEqual(infra, is_infra)
                self.assertEqual(report.get("errors"), str(int(is_infra)))
                self.assertEqual(report.get("failures"),
                                 str(int(code in (1, 3, 4))))
                self.assertEqual(manifest["cases"][0]["exit_code"], code)
                trailer = (b'\nsuccess!\n' if code == 0 else
                           f'LTest verified target failure: {code}\n'.encode() if code in (1, 3, 4) else b'')
                self.assertEqual(self.raw_logs, [b'strategy = pct\nseed = 1729\n' + raw + trailer])
                if code:
                    diagnostic = report.findtext("testcase/error" if is_infra
                                                 else "testcase/failure")
                    self.assertIn(r"\xff\x80", diagnostic)

    def test_doctest_exclusions_match_discovery_and_execution(self):
        result, _, manifest, calls, infra = self.invoke(
            '<doctest><TestCase name="bounded"/></doctest>',
            options=['--case-filter=*,!stress*,!slow'])
        self.assertEqual(result, 0)
        self.assertFalse(infra)
        self.assertEqual([case['name'] for case in manifest['cases']], ['bounded'])
        for call in self.discovery_calls + calls:
            self.assertIn('--test-case=*', call.args[0])
            self.assertIn('--test-case-exclude=stress*,slow', call.args[0])

    def test_discovered_cases_partition_once_with_distinct_seeds(self):
        # Commas, wildcards and duplicate names must use ordinal selection.
        query = '<doctest>' + ''.join(
            '<TestCase name="same,*"/>' for _ in range(9)) + '</doctest>'
        for run in (1, 2):
            ordinals = []
            for shard in range(4):
                result, _, manifest, calls, infra = self.invoke(
                    query, shard=shard, shards=4, run=run)
                self.assertEqual(result, 0)
                self.assertFalse(infra)
                self.assertEqual(manifest["seed"], 1728 + run)
                ordinals.extend(case["ordinal"] for case in manifest["cases"])
                for call, case in zip(calls, manifest["cases"]):
                    self.assertIn(f"--first={case['ordinal']}", call.args[0])
                    self.assertIn(f"--last={case['ordinal']}", call.args[0])
            self.assertEqual(sorted(ordinals), list(range(1, 10)))

    def test_infrastructure_does_not_become_target_failure(self):
        for code in (2, -11, 127):
            result, report, _, _, infra = self.invoke(
                '<doctest><TestCase name="one"/></doctest>', code=code)
            self.assertEqual(result, 2)
            self.assertTrue(infra)
            self.assertEqual(report.get("errors"), "1")
            self.assertEqual(report.get("failures"), "0")

    def test_known_target_failures(self):
        for code in (1, 3, 4):
            result, report, _, _, infra = self.invoke(
                '<doctest><TestCase name="one"/></doctest>', code=code)
            self.assertEqual(result, 1)
            self.assertFalse(infra)
            self.assertEqual(report.get("failures"), "1")

    def test_failure_reports_accept_colored_and_binary_diagnostics(self):
        log = "\x1b[31mfailed\x1b[0m\n\tbad: \x00\x08\ufffe\n"
        for code, element in ((1, "failure"), (2, "error")):
            result, report, _, _, infra = self.invoke(
                '<doctest><TestCase name="one"/></doctest>', code=code, log=log)
            self.assertEqual(result, code)
            self.assertEqual(infra, code == 2)
            self.assertEqual(report.find("testcase/" + element).text,
                             "strategy = pct\nseed = 1729\nfailed\n\tbad: \ufffd\ufffd\ufffd\n" +
                             ("LTest verified target failure: 1\n" if code == 1 else ""))

    def test_catch2_v2_whole_program_requires_cases_in_every_round(self):
        document = '<Catch><Group><TestCase name="one,two"/></Group></Catch>'
        options = ("--framework=catch2-v2", "--rounds=2")
        result, _, _, calls, infra = self.invoke(
            "", options=options, log=document * 2)
        self.assertEqual(result, 0)
        self.assertFalse(infra)
        self.assertNotIn("--shard-count", " ".join(calls[0].args[0]))
        for log in ("", document, '<Catch><Group/></Catch>' * 2):
            result, report, _, _, infra = self.invoke("", options=options, log=log)
            self.assertEqual(result, 2)
            self.assertTrue(infra)
            self.assertEqual(report.get("errors"), "1")

    def test_empty_or_malformed_discovery_fails(self):
        for query in ('<doctest/>', 'invalid xml'):
            result, report, _, calls, infra = self.invoke(query)
            self.assertEqual(result, 2)
            self.assertTrue(infra)
            self.assertEqual(calls, [])
            self.assertEqual(report.get("errors"), "1")

    def test_campaign_cannot_succeed_without_exploration_or_recorded_seed(self):
        for option in ("--rounds=0", "--seed=0", "--seed=-1"):
            result, _, _, calls, infra = self.invoke("<doctest/>", options=[option])
            self.assertEqual(result, 2)
            self.assertTrue(infra)
            self.assertEqual(calls, [])

    def test_standalone_runs_whole_executable_without_framework_flags(self):
        for code, expected in ((0, 0), (1, 1), (2, 2), (3, 1), (4, 1), (-11, 2)):
            result, report, manifest, calls, infra = self.invoke(
                "not queried", code=code, run=2,
                options=["--framework=executable"])
            self.assertEqual(result, expected)
            self.assertEqual(manifest["framework"], "executable")
            self.assertEqual(manifest["seed"], 1730)
            self.assertEqual(manifest["cases"], [
                dict(name="binary", ordinal=1, exit_code=code)])
            self.assertEqual(calls[0].args[0], [
                "binary", "--strategy", "pct", "--seed", "1730",
                "--rounds", "20", "--"])
            self.assertEqual(calls[0].kwargs['env']['LD_PRELOAD'], 'preload.so')
            self.assertEqual(report.get("tests"), "1")
            self.assertEqual(infra, expected == 2)

    def test_standalone_rejects_case_sharding(self):
        result, _, _, calls, infra = self.invoke(
            "not queried", shards=2, options=["--framework=executable"])
        self.assertEqual(result, 2)
        self.assertTrue(infra)
        self.assertEqual(calls, [])

    def test_expected_failure_uses_runtime_and_requires_the_matching_report(self):
        options = ['--framework=executable', '--expected-failure=4']
        result, _, manifest, calls, infra = self.invoke(
            '', options=options, log='LTest verified target failure: 4\n')
        self.assertEqual(result, 0)
        self.assertFalse(infra)
        self.assertIn('--expect_failure', calls[0].args[0])
        self.assertEqual(manifest['cases'][0]['expected_failure'], 4)
        for code, log, expected in [
            (2, 'LTest verified target failure: 4\n', 2),
            (-11, 'LTest verified target failure: 4\n', 2),
            (0, '', 2),
            (0, 'LTest verified target failure: 1\n', 1),
        ]:
            with self.subTest(code=code, log=log):
                result, _, _, _, infra = self.invoke(
                    '', options=options, code=code, log=log)
                self.assertEqual(result, expected)
                self.assertEqual(infra, expected == 2)

    def test_completion_markers_require_every_round_without_filtering_text(self):
        options = ['--framework=executable', '--rounds=3',
                   '--completion-marker=COMPLETE']
        for count in (0, 2, 3, 4):
            result, _, manifest, _, infra = self.invoke(
                '', options=options,
                log='Recovered from infrastructure failure\n' + 'COMPLETE\n' * count)
            self.assertEqual(result, 0 if count == 3 else 2)
            self.assertEqual(infra, count != 3)
            self.assertEqual(manifest['cases'][0]['completed_rounds'], count)
        result, _, _, _, infra = self.invoke(
            '', options=options, code=1, log='target assertion failed\n')
        self.assertEqual(result, 1)
        self.assertFalse(infra)

    def test_minitest_discovery_filters_and_shards_existing_names(self):
        listing = 'Expected test name argument.\n   Supported tests are:\n' + ''.join(
            f'      {name}\n' for name in ('create', 'enqueue', 'full_api<T>', 'threaded'))
        query = subprocess.CalledProcessError(255, ['native', '--run'], output=listing)
        names = []
        for shard in range(2):
            result, _, manifest, calls, infra = self.invoke(
                query, shard=shard, shards=2,
                options=['--framework=minitest', '--case-filter=*,!create,!threaded',
                         '--app-arg=--iterations', '--app-arg=1'])
            self.assertEqual(result, 0)
            self.assertFalse(infra)
            names += [c['name'] for c in manifest['cases']]
            command = calls[0].args[0]
            self.assertEqual(command[-5:], [
                '--disable-prompt', '--run', manifest['cases'][0]['name'],
                '--iterations', '1'])
        self.assertEqual(names, ['enqueue', 'full_api<T>'])

    def test_minitest_unexpected_exit_or_listing_is_infrastructure(self):
        for query in ('unexpected success',
                      subprocess.CalledProcessError(2, ['native'], output='failed'),
                      subprocess.CalledProcessError(255, ['native'], output='no names')):
            result, report, _, calls, infra = self.invoke(
                query, options=['--framework=minitest'])
            self.assertEqual(result, 2)
            self.assertEqual(report.get('errors'), '1')
            self.assertTrue(infra)
            self.assertEqual(calls, [])

    def test_gtest_typed_names_disabled_cases_and_no_double_sharding(self):
        query = ('Queue/0.  # TypeParam = int\n  Works\n  DISABLED_Slow\n'
                 'DISABLED_Queue.\n  Hidden\n'
                 'Values/Queue.\n  Push/0  # GetParam() = 42\n')
        names = []
        for shard in range(2):
            result, _, manifest, calls, infra = self.invoke(
                query, shard=shard, shards=2, options=['--framework=gtest'])
            self.assertEqual(result, 0)
            self.assertFalse(infra)
            names += [case['name'] for case in manifest['cases']]
            self.assertFalse(any(key.startswith('GTEST_')
                                 for key in calls[0].kwargs['env']))
        self.assertEqual(names, ['Queue/0.Works', 'Values/Queue.Push/0'])

    def test_gtest_cannot_succeed_with_zero_or_extra_selected_cases(self):
        for count in (0, 2):
            result, report, _, _, infra = self.invoke(
                'Queue.\n  Push\n', options=['--framework=gtest'], gtest_count=count)
            self.assertEqual(result, 2)
            self.assertTrue(infra)
            self.assertEqual(report.get('errors'), '1')

    def test_catch2_selects_one_case_by_ordinal_including_special_names(self):
        xml = ET.Element('MatchingTests')
        for name in ('same,*', 'quote [x]'):
            ET.SubElement(ET.SubElement(xml, 'TestCase'), 'Name').text = name
        query = ET.tostring(xml, encoding='unicode')
        names = []
        for shard in range(2):
            result, _, manifest, calls, infra = self.invoke(
                query, shard=shard, shards=2, run=2,
                options=['--framework=catch2'])
            self.assertEqual(result, 0)
            self.assertFalse(infra)
            self.assertEqual(manifest['framework_seed'], 1730)
            names += [case['name'] for case in manifest['cases']]
            self.assertIn('--shard-count=2', calls[0].args[0])
            self.assertIn('--shard-index=' + str(shard), calls[0].args[0])
            self.assertNotIn('BAZEL_TEST', calls[0].kwargs['env'])
            self.assertNotIn('TEST_TOTAL_SHARDS', calls[0].kwargs['env'])
        self.assertEqual(names, ['same,*', 'quote [x]'])

    def test_catch2_cannot_succeed_without_exact_case_selection(self):
        for count in (0, 2):
            result, report, _, _, infra = self.invoke(
                '<MatchingTests><TestCase><Name>one</Name></TestCase></MatchingTests>',
                options=['--framework=catch2'], gtest_count=count)
            self.assertEqual(result, 2)
            self.assertTrue(infra)
            self.assertEqual(report.get('errors'), '1')

    def test_catch2_xml_trims_ascii_whitespace_but_discovery_names_are_preserved(self):
        for name in (" \tbasic async test \n", "\u00a0name\u00a0"):
            xml = ET.Element('MatchingTests')
            ET.SubElement(ET.SubElement(xml, 'TestCase'), 'Name').text = name
            result, report, manifest, _, infra = self.invoke(
                ET.tostring(xml, encoding='unicode'), options=['--framework=catch2'])
            self.assertEqual(result, 0)
            self.assertFalse(infra)
            self.assertEqual(manifest['cases'][0]['name'], name)
            self.assertEqual(report.find('testcase').get('name'), name)

    def test_acutest_discovers_filters_and_runs_exact_names_without_subprocesses(self):
        query = 'Unit tests:\n  prefix\n  prefix, special [x]\n  slow\n'
        names = []
        for shard in range(2):
            result, _, manifest, calls, infra = self.invoke(
                query, shard=shard, shards=2, run=2,
                options=['--framework=acutest', '--case-filter=*,!slow'])
            self.assertEqual(result, 0)
            self.assertFalse(infra)
            self.assertEqual(manifest['seed'], 1730)
            names += [case['name'] for case in manifest['cases']]
            self.assertEqual(calls[0].args[0][-2:], ['--', names[-1]])
            self.assertIn('--exec=never', calls[0].args[0])
        self.assertEqual(names, ['prefix', 'prefix, special [x]'])

    def test_acutest_cannot_succeed_with_empty_or_multiple_native_results(self):
        for count in (0, 2):
            result, report, _, _, infra = self.invoke(
                'Unit tests:\n  one\n', options=['--framework=acutest'],
                gtest_count=count)
            self.assertEqual(result, 2)
            self.assertTrue(infra)
            self.assertEqual(report.get('errors'), '1')

    def test_acutest_rejects_malformed_or_duplicate_discovery(self):
        for query in ('wrong\n', 'Unit tests:\n', 'Unit tests:\n  one\n  one\n'):
            result, _, _, calls, infra = self.invoke(query, options=['--framework=acutest'])
            self.assertEqual(result, 2)
            self.assertTrue(infra)
            self.assertEqual(calls, [])


if __name__ == "__main__":
    unittest.main()
