"""Execution evidence shared by the Bazel adapter and campaign auditors."""

import re
import xml.etree.ElementTree as ET


def require(condition, message):
    if not condition:
        raise ValueError(message)


def verify_runtime(log, strategy, seed, code, expected_failure=0):
    """Check the SDK's own verdict before applying any native output oracle."""
    if code not in (0, 1, 3, 4):
        return code
    strategy = 'round-robin' if strategy == 'rr' else strategy
    require(f'strategy = {strategy}\nseed = {seed}\n'.encode() in log,
            'missing LTest strategy or seed')
    require(b'LTest infrastructure failure:' not in log, 'LTest reported an infrastructure failure')
    reports = re.findall(rb'LTest verified target failure: ([134])$', log, re.M)
    if code or expected_failure:
        require(len(reports) == 1, 'missing or ambiguous verified target failure')
        actual = int(reports[0])
        require(not code or actual == code, 'verified failure and exit code disagree')
        return 0 if not code and actual == expected_failure else actual
    # A target can write stdout without a final newline before the SDK verdict.
    require(not reports and log.endswith(b'success!\n'), 'missing LTest success report')
    return 0


def documents(log, tag, rounds):
    reports = re.findall(b'<' + tag + rb'\b.*?</' + tag + b'>', log, re.S)
    require(len(reports) == rounds,
            f'expected {rounds} {tag.decode()} reports, got {len(reports)}')
    return [ET.fromstring(report) for report in reports]


def check_boost_report(log, expected_names, rounds=1):
    for root in documents(log, b'TestResult', rounds):
        cases = root.findall('.//TestCase')
        suite = root.find('TestSuite')
        if (suite is None or sorted(c.get('name') for c in cases) != sorted(expected_names)
                or any(c.get('result') != 'passed' for c in cases)
                or suite.get('result') != 'passed'
                or suite.get('test_cases_passed') != str(len(expected_names))
                or suite.get('test_cases_failed') != '0'
                or suite.get('assertions_failed') != '0'):
            return False
    return True


def validate_pass(framework, name, log, rounds, *, location=None, gtest_xml=None,
                  completion_markers=(), upstream_cases=(), upstream_boost_cases=()):
    """Validate successful attempts. Return True for a framework skip."""
    for marker in completion_markers:
        require(log.count(marker.encode()) >= rounds, f'missing completion marker {marker!r}')
    if upstream_boost_cases:
        require(check_boost_report(log, upstream_boost_cases, rounds), 'Boost.Test report mismatch')
    if framework == 'gtest':
        # The XML file is overwritten each round. The raw console log retains
        # the selected test and its outcome for every child.
        cases = ET.fromstring(gtest_xml).findall('.//testcase')
        require(len(cases) == 1 and cases[0].get('status') == 'run'
                and cases[0].get('classname') + '.' + cases[0].get('name') == name
                and cases[0].find('failure') is None and cases[0].find('error') is None,
                'GoogleTest case mismatch')
        skipped = cases[0].find('skipped') is not None
        if rounds > 1:
            starts = re.findall(rb'^\[ RUN      \] (\S+)', log, re.M)
            require(starts == [name.encode()] * rounds, 'GoogleTest round selection mismatch')
            passed = re.findall(rb'^\[       OK \] (\S+)', log, re.M)
            require(skipped or passed == starts, 'GoogleTest incomplete rounds')
        return skipped
    if framework == 'catch2-v2':
        for root in documents(log, b'Catch', rounds):
            cases = root.findall('Group/TestCase')
            require(cases, 'Catch2 v2 ran no cases')
            if upstream_cases:
                require(sorted(c.get('name') for c in cases) == sorted(upstream_cases)
                        and root.find('OverallResults').get('failures') == '0'
                        and all(c.find('OverallResult').get('success') == 'true' for c in cases),
                        'Catch2 v2 report mismatch')
    elif framework == 'doctest':
        for root in documents(log, b'doctest', rounds):
            cases = [c for c in root.findall('.//TestCase') if c.get('skipped') != 'true']
            require(len(cases) == 1 and cases[0].get('name') == name
                    and cases[0].find('OverallResultsAsserts').get('test_case_success') == 'true'
                    and root.find('OverallResultsAsserts').get('failures') == '0',
                    'doctest case mismatch')
            if location:
                require(all(cases[0].get(k) == v for k, v in location.items()),
                        'doctest source location mismatch')
    elif framework == 'catch2':
        for root in documents(log, b'Catch2TestRun', rounds):
            cases = root.findall('TestCase')
            require(len(cases) == 1 and cases[0].get('name') == name.strip(' \t\r\n')
                    and root.find('OverallResults').get('failures') == '0',
                    'Catch2 case mismatch')
    elif framework == 'minitest':
        require(log.count(b'All selected tests passed.') == rounds
                and b'Test(s) failed!' not in log, 'incomplete minitest execution')
    elif framework == 'acutest':
        records = re.findall(rb'^(not ok|ok) ([0-9]+) - (.*)$', log, re.M)
        expected = (b'ok', b'1', name.encode())
        skipped = (b'ok', b'1', name.encode() + b' # SKIP')
        require(len(records) == rounds and all(r in (expected, skipped) for r in records)
                and len(re.findall(rb'^1\.\.1$', log, re.M)) == rounds,
                'Acutest case/round selection mismatch')
        return all(r == skipped for r in records)
    else:
        require(framework == 'executable', f'unknown framework {framework}')
    return False
