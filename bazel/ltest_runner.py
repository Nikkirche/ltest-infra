"""The framework adapter only: Bazel owns scheduling, caching and artifacts."""

import argparse
import fnmatch
import json
import os
from pathlib import Path
import re
import socket
import subprocess
import sys
import time
import xml.etree.ElementTree as ET


OUTPUT_BEGIN = b"LTEST_FATE_OUTPUT_BEGIN\n"
OUTPUT_END = b"LTEST_FATE_OUTPUT_END\n"


def check_output_oracle(args, log_path, output, ordinal):
    """Run the native upstream oracle on each completed child execution."""
    raw = log_path.read_bytes()
    blocks = re.findall(re.escape(OUTPUT_BEGIN) + b"(.*?)" +
                        re.escape(OUTPUT_END), raw, re.DOTALL)
    if len(blocks) != args.rounds:
        raise RuntimeError("output oracle missed a completed execution")
    records = []
    for round_index, contents in enumerate(blocks, 1):
        actual = output / f"case-{ordinal}-round-{round_index}.stdout"
        actual.write_bytes(contents)
        oracle_log = output / f"case-{ordinal}-round-{round_index}.oracle.log"
        command = [args.oracle, "--input", str(actual),
                   "--reference", args.output_reference or "/dev/null",
                   *args.oracle_arg]
        stderr_path = output / f"case-{ordinal}.stderr"
        if stderr_path.exists():
            command += ["--stderr", str(stderr_path)]
        with oracle_log.open("wb") as stream:
            result = subprocess.run(command, stdout=stream,
                                    stderr=subprocess.STDOUT)
        records.append(dict(round=round_index, exit_code=result.returncode,
                            stdout=actual.name, log=oracle_log.name))
        if result.returncode and result.returncode != 77:
            with log_path.open("ab") as stream:
                stream.write(b"\nUpstream output oracle failed:\n")
                stream.write(oracle_log.read_bytes())
            return (1 if result.returncode == 1 else 2), records
    return (77 if all(record["exit_code"] == 77 for record in records) else 0), records


def glob_cases(names, expression):
    if any(not name for name in names) or len(names) != len(set(names)):
        raise RuntimeError("invalid or duplicate test name")
    patterns = expression.split(",")
    positive = [p for p in patterns if not p.startswith("!")]
    negative = [p[1:] for p in patterns if p.startswith("!")]
    return [ET.Element("TestCase", name=name) for name in names
            if (not positive or any(fnmatch.fnmatchcase(name, p) for p in positive))
            and not any(fnmatch.fnmatchcase(name, p) for p in negative)]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("binary")
    parser.add_argument("discovery")
    parser.add_argument("preload")
    parser.add_argument("--framework", choices=("acutest", "catch2", "catch2-v2", "doctest", "gtest", "minitest", "executable"),
                        default="doctest")
    parser.add_argument("--strategy", required=True)
    parser.add_argument("--case-filter", default="*")
    parser.add_argument("--seed", type=int, default=1729)
    parser.add_argument("--rounds", type=int, default=20)
    parser.add_argument("--app-arg", action="append", default=[])
    parser.add_argument("--expected-failure", type=int, choices=(0, 1, 3, 4), default=0)
    parser.add_argument("--completion-marker", default="")
    parser.add_argument("--oracle")
    parser.add_argument("--oracle-arg", action="append", default=[])
    parser.add_argument("--output-reference")
    parser.add_argument("--execution-timeout", type=int, default=0)
    parser.add_argument("--report-only", action="store_true")
    args = parser.parse_args()
    shard = int(os.environ.get("TEST_SHARD_INDEX", "0"))
    shards = int(os.environ.get("TEST_TOTAL_SHARDS", "1"))
    seed = args.seed + int(os.environ.get("TEST_RANDOM_SEED", "1")) - 1
    if "TEST_SHARD_STATUS_FILE" in os.environ:
        Path(os.environ["TEST_SHARD_STATUS_FILE"]).touch()
    output = Path(os.environ["TEST_UNDECLARED_OUTPUTS_DIR"])
    output.mkdir(parents=True, exist_ok=True)
    suite = ET.Element("testsuite", name=args.strategy)
    infrastructure = False
    environment = {key: value for key, value in os.environ.items()
                   if args.framework != "gtest" or not key.startswith("GTEST_")}
    if args.framework == "catch2":
        # Catch2's Bazel integration otherwise overrides explicit case shards.
        for key in ("BAZEL_TEST", "TEST_TOTAL_SHARDS", "TEST_SHARD_INDEX",
                    "TEST_SHARD_STATUS_FILE", "TESTBRIDGE_TEST_ONLY", "XML_OUTPUT_FILE"):
            environment.pop(key, None)
    filters = ["--order-by=file", "--no-skip=false",
               "--test-case=" + args.case_filter, "--no-colors",
               "--reporters=xml", "--no-skipped-summary=true"]
    try:
        if args.rounds < 1 or not 0 < seed < 2**64:
            raise RuntimeError("rounds and seed must be positive; seed must fit uint64")
        if args.execution_timeout < 0:
            raise RuntimeError("execution timeout must be nonnegative")
        if not 0 <= shard < shards:
            raise RuntimeError("invalid Bazel shard index/count")
        if args.framework == "doctest":
            # doctest uses a separate option for exclusions, unlike minitest.
            patterns = args.case_filter.split(",")
            included = [p for p in patterns if not p.startswith("!")]
            excluded = [p[1:] for p in patterns if p.startswith("!")]
            filters[2] = "--test-case=" + (",".join(included) or "*")
            if excluded:
                filters.append("--test-case-exclude=" + ",".join(excluded))
            query = subprocess.check_output(
                [args.discovery, *filters, "--list-test-cases"], text=True)
            (output / "discovery.xml").write_text(query)
            cases = ET.fromstring(query).findall("TestCase")
        elif args.framework == "catch2":
            filters = [args.case_filter, "--order=lex", "--reporter=xml",
                       "--colour-mode=none", "--rng-seed=" + str(seed & 0xffffffff)]
            query = subprocess.check_output(
                [args.discovery, *filters, "--list-tests"], text=True, env=environment)
            (output / "discovery.xml").write_text(query)
            cases = [ET.Element("TestCase", name=case.findtext("Name", ""))
                     for case in ET.fromstring(query).findall("TestCase")]
            if any(not case.get("name") for case in cases):
                raise RuntimeError("Catch2 discovery contains an unnamed case")
        elif args.framework == "gtest":
            query = subprocess.check_output(
                [args.discovery, "--gtest_list_tests", "--gtest_color=no",
                 "--gtest_filter=" + args.case_filter, "--gtest_output="],
                text=True, env=environment)
            (output / "discovery.txt").write_text(query)
            names, group = [], ""
            for line in query.splitlines():
                name = line.split("#", 1)[0].strip()
                if not line.startswith(" ") and name.endswith("."):
                    group = name
                elif line.startswith("  ") and name and group:
                    full = group + name
                    if not any(part.startswith("DISABLED_")
                               for part in full.replace(".", "/").split("/")):
                        names.append(full)
            if len(names) != len(set(names)):
                raise RuntimeError("duplicate GoogleTest names")
            cases = [ET.Element("TestCase", name=name) for name in names]
        elif args.framework == "minitest":
            # Both pinned moodycamel harnesses list names on a missing --run
            # argument, then return -1 (255). No test body executes here.
            try:
                subprocess.check_output([args.discovery, "--run"], text=True,
                                        stderr=subprocess.STDOUT)
                raise RuntimeError("minitest discovery unexpectedly succeeded")
            except subprocess.CalledProcessError as error:
                if error.returncode != 255:
                    raise
                query = error.output
            (output / "discovery.txt").write_text(query)
            listing = query.split("   Supported tests are:\n", 1)
            if len(listing) != 2:
                raise RuntimeError("minitest discovery did not list test names")
            names = []
            for line in listing[1].splitlines():
                if not line.startswith("      "):
                    break
                name = line.strip()
                if not name or name in names:
                    raise RuntimeError("invalid or duplicate minitest name")
                names.append(name)
            cases = glob_cases(names, args.case_filter)
        elif args.framework == "acutest":
            query = subprocess.check_output([args.discovery, "--list"], text=True)
            (output / "discovery.txt").write_text(query)
            if not query.startswith("Unit tests:\n"):
                raise RuntimeError("Acutest discovery did not list test names")
            lines = query.splitlines()[1:]
            if any(not line.startswith("  ") for line in lines):
                raise RuntimeError("malformed Acutest name listing")
            cases = glob_cases([line[2:] for line in lines], args.case_filter)
        else:
            if shards != 1:
                raise RuntimeError("standalone executables cannot be case-sharded")
            cases = [ET.Element("TestCase", name=Path(args.binary).name)]
        if not cases:
            raise RuntimeError("discovery selected no test cases")
        manifest = dict(worker=socket.gethostname(), framework=args.framework,
                        strategy=args.strategy,
                        seed=seed, rounds=args.rounds, app_args=args.app_arg, shard=shard,
                        shards=shards, cases=[])
        if args.framework == "catch2":
            manifest["framework_seed"] = seed & 0xffffffff
        for index, case in enumerate(cases):
            if index % shards != shard:
                continue
            command = [args.binary, "--strategy", args.strategy,
                       "--seed", str(seed), "--rounds", str(args.rounds),
                       *(["--expect_failure"] if args.expected_failure else []), "--"]
            if args.framework == "doctest":
                command += [*filters, "--first=" + str(index + 1),
                            "--last=" + str(index + 1)]
            elif args.framework == "minitest":
                command += ["--disable-prompt", "--run", case.attrib["name"]]
            elif args.framework == "acutest":
                command += ["--exec=never", "--tap", "--color=never", "--",
                            case.attrib["name"]]
            elif args.framework == "gtest":
                native_report = output / f"case-{index + 1}.xml"
                command += ["--gtest_filter=" + case.attrib["name"],
                            "--gtest_color=no", "--gtest_repeat=1", "--gtest_shuffle=0",
                            "--gtest_output=xml:" + str(native_report)]
            elif args.framework == "catch2":
                command += [*filters, "--shard-count=" + str(len(cases)),
                            "--shard-index=" + str(index)]
            command += args.app_arg
            start = time.monotonic()
            log_path = output / f"case-{index + 1}.log"
            with log_path.open("w") as log_file:
                test_environment = dict(environment, LD_BIND_NOW="1")
                previous_preload = test_environment.get("LD_PRELOAD", "")
                test_environment["LD_PRELOAD"] = args.preload + (
                    ":" + previous_preload if previous_preload else "")
                if args.execution_timeout:
                    # Keep the timeout supervisor native. Its process group
                    # includes the fresh-child attempt, so expiry kills both
                    # processes and leaves enough time to publish artifacts.
                    command = ["/usr/bin/timeout", "--signal=TERM", "--kill-after=5",
                               str(args.execution_timeout), "/usr/bin/env",
                               "LD_PRELOAD=" + test_environment.pop("LD_PRELOAD"),
                               *command]
                if args.oracle:
                    stderr_path = output / f"case-{index + 1}.stderr"
                    with stderr_path.open("wb") as stderr_file:
                        result = subprocess.run(command, stdout=log_file,
                                                stderr=stderr_file,
                                                env=test_environment)
                else:
                    result = subprocess.run(command, stdout=log_file,
                                            stderr=subprocess.STDOUT, text=True,
                                            env=test_environment)
            if args.execution_timeout and result.returncode in (124, 137):
                with log_path.open("a") as stream:
                    stream.write(f"\nExecution exceeded the {args.execution_timeout}s "
                                 "budget; incomplete attempt, not a target failure.\n")
            # Upstream tests can print arbitrary bytes, including invalid UTF-8
            # vectors. Keep the raw artifact and escape bytes for diagnostics.
            oracle_records = []
            if args.oracle and not result.returncode:
                try:
                    result.returncode, oracle_records = check_output_oracle(
                        args, log_path, output, index + 1)
                except (OSError, RuntimeError) as error:
                    result.returncode = 2
                    with log_path.open("a") as stream:
                        stream.write(f"\nOutput oracle protocol error: {error}\n")
            if args.oracle:
                with log_path.open("ab") as stream:
                    stream.write(b"\n--- target stderr ---\n")
                    stream.write(stderr_path.read_bytes())
            log = log_path.read_text(errors="backslashreplace")
            skipped = bool(args.oracle and result.returncode == 77)
            if skipped:
                result.returncode = 0
            if args.expected_failure and not result.returncode:
                reports = re.findall(r"^LTest verified target failure: ([134])$",
                                     log, re.MULTILINE)
                actual = int(reports[-1]) if reports else None
                if actual != args.expected_failure:
                    result.returncode = actual or 2
                    diagnostic = (f"\nExpected LTest failure {args.expected_failure}, "
                                  f"got {actual if actual else 'no verified report'}.\n")
                    log += diagnostic
                    with log_path.open("a") as stream:
                        stream.write(diagnostic)
            if args.completion_marker:
                completed = log.count(args.completion_marker)
                if not result.returncode and completed != args.rounds:
                    result.returncode = 2
                    diagnostic = (f"\nIncomplete execution: expected {args.rounds} "
                                  f"completion markers, got {completed}.\n")
                    log += diagnostic
                    with log_path.open("a") as stream:
                        stream.write(diagnostic)
            if args.framework == "catch2-v2" and not result.returncode:
                documents = re.findall(r"<Catch\b.*?</Catch>", log, re.DOTALL)
                reports = [ET.fromstring(document) for document in documents]
                if len(reports) != args.rounds or any(
                    not report.findall("Group/TestCase") for report in reports
                ):
                    result.returncode = 2
                    log += "\nFramework protocol error: Catch2 v2 ran no cases or missed rounds\n"
                    log_path.write_text(log)
            if args.framework == "acutest" and not result.returncode:
                records = re.findall(r"^(not ok|ok) ([0-9]+) - (.*)$", log, re.MULTILINE)
                expected = ("ok", "1", case.attrib["name"])
                skipped_record = ("ok", "1", case.attrib["name"] + " # SKIP")
                if len(records) != args.rounds or any(
                    record not in (expected, skipped_record) for record in records
                ) or len(re.findall(r"^1\.\.1$", log, re.MULTILINE)) != args.rounds:
                    result.returncode = 2
                    log += "\nFramework protocol error: Acutest case/round selection mismatch\n"
                    log_path.write_text(log)
                else:
                    skipped = all(record == skipped_record for record in records)
            if args.framework == "catch2" and not result.returncode:
                documents = re.findall(r"<Catch2TestRun\b.*?</Catch2TestRun>", log, re.DOTALL)
                executed = [ET.fromstring(document).findall("TestCase") for document in documents]
                if len(executed) != args.rounds or any(
                    len(cases_run) != 1 or cases_run[0].get("name") != case.attrib["name"].strip(" \t\r\n")
                    for cases_run in executed
                ):
                    result.returncode = 2
                    log += "\nFramework protocol error: Catch2 case/round selection mismatch\n"
                    log_path.write_text(log)
            if args.framework == "gtest" and not result.returncode:
                try:
                    native_cases = ET.parse(native_report).findall(".//testcase")
                    if len(native_cases) != 1 or native_cases[0].get("status") != "run" or (
                        native_cases[0].get("classname") + "." + native_cases[0].get("name")
                    ) != case.attrib["name"]:
                        raise RuntimeError("GoogleTest did not run exactly the selected case")
                    skipped = native_cases[0].find("skipped") is not None
                except (OSError, ET.ParseError, RuntimeError, TypeError) as error:
                    result.returncode = 2
                    log += f"\nFramework protocol error: {error}\n"
                    log_path.write_text(log)
            print(f"{case.attrib['name']}: exit {result.returncode}", flush=True)
            test = ET.SubElement(suite, "testcase", name=case.attrib["name"],
                                 time=str(time.monotonic() - start))
            if skipped:
                ET.SubElement(test, "skipped")
            if result.returncode:
                is_infra = result.returncode not in (1, 3, 4)
                supervisor_failed = args.execution_timeout and result.returncode in (125, 126, 127)
                infrastructure |= is_infra and (not args.report_only or supervisor_failed)
                ET.SubElement(test, "error" if is_infra else "failure",
                              message=f"LTest exit {result.returncode}").text = log
                print(log, flush=True)
            manifest["cases"].append(dict(name=case.attrib["name"],
                                          ordinal=index + 1,
                                          exit_code=result.returncode))
            if args.expected_failure:
                manifest["cases"][-1]["expected_failure"] = args.expected_failure
            if args.completion_marker:
                manifest["cases"][-1]["completed_rounds"] = completed
            if args.oracle:
                manifest["cases"][-1]["output_oracle"] = oracle_records
        (output / "manifest.json").write_text(json.dumps(manifest, indent=2))
    except (OSError, ValueError, KeyError, ET.ParseError, RuntimeError,
            subprocess.CalledProcessError) as error:
        infrastructure = True
        test = ET.SubElement(suite, "testcase", name="discovery/execution")
        ET.SubElement(test, "error", message=str(error))
        print(f"Infrastructure failure: {error}", file=sys.stderr)
    suite.set("tests", str(len(suite.findall("testcase"))))
    suite.set("failures", str(len(suite.findall("testcase/failure"))))
    suite.set("errors", str(len(suite.findall(".//error"))))
    report = ET.tostring(suite, encoding="unicode")
    # Keep raw logs as artifacts; XML 1.0 cannot contain terminal controls.
    report = re.sub(r"\x1b\[[0-?]*[ -/]*[@-~]", "", report)
    report = re.sub(r"[\x00-\x08\x0b\x0c\x0e-\x1f\ud800-\udfff\ufffe\uffff]",
                    "\ufffd", report)
    Path(os.environ["XML_OUTPUT_FILE"]).write_text(report)
    if infrastructure and "TEST_INFRASTRUCTURE_FAILURE_FILE" in os.environ:
        Path(os.environ["TEST_INFRASTRUCTURE_FAILURE_FILE"]).write_text(
            "ltest\nDiscovery or execution did not complete\n")
    return 2 if infrastructure else int(not args.report_only and bool(suite.findall("testcase/failure")))


if __name__ == "__main__":
    sys.exit(main())
