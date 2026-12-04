#!/usr/bin/env python3
"""Share the pinned upstream operation bodies between the two runners."""

from pathlib import Path
import re
import sys


MAIN_CASES = {
    "pthread": (
        "test_pthread_thread", "test_pthread_mutex", "test_pthread_rwlock", "test_pthread_sem",
    ),
    "memory_order": (
        "coherent_read_read_test", *(f"order_relaxed_test<{i}>" for i in range(5)),
        "reorder_single_var_test", "acq_rel_test", "seq_cst_test<0>", "seq_cst_test<1>",
        "reordering_test", "reordering_test2", "cc_transitive_test", "occasional_test",
    ),
    "compare_swap": tuple(f"cas_spurious_fail_test<{i}>" for i in range(3)),
    "mutex": (
        "test_mutex", "test_deadlock", "test_deadlock2", "test_mutex_recursion", "test_mutex_try_lock",
    ),
    "condvar": ("test_condvar", "test_condvar2"),
    "futex": ("test_futex", "test_futex_deadlock", "test_futex_sync1", "test_futex_sync2"),
    "dyn_thread": ("dyn_thread_basic_test",),
    "thread_local": ("tls_basic_test", "tls_reset_test", "tls_global_test"),
}


def location_arguments(source):
    calls = re.sub(r"\b(lock|unlock|try_lock|notify_one|notify_all)\(\$\)",
                   r"\1(RELACY_ONLY_LOCATION)", source)
    return (calls.replace("($)", " RELACY_LOCATION")
            .replace(", $", " RELACY_LOCATION_ARGUMENT"))


def extract_main_cases(source, upstream_cases):
    text = source.read_text()
    declarations = re.finditer(r"(?ms)^(?:template\s*<[^\n]+>\n)?struct (\w+)\b.*?^};", text)
    definitions = {decl[1]: decl[0] for decl in declarations}
    selected = MAIN_CASES[source.stem]
    fixtures = {}
    registrations = []
    names = set()
    for case in selected:
        name = case.partition("<")[0]
        if case not in upstream_cases or name not in definitions:
            raise SystemExit(f"Missing upstream case {case}")
        definition = definitions[name]
        case_id = case.replace("<", "_").removesuffix(">")
        expected = "deadlock" if "rl::test_result_deadlock>" in definition else "complete"
        if "rl::test_result_until_condition_hit" in definition and case != "seq_cst_test<1>":
            expected = "witness"
        if "rl::test_result_user_assert_failed>" in definition:
            expected = "assertion"
        names.add(case_id)
        registrations.append(f"RELACY_CASE({source.stem}, {case_id}, {expected}, {case})")
        fixtures[name] = definition

    bodies = "\n".join(fixtures.values()).replace("cv.wait(mtx, $);", "RELACY_WAIT(cv, mtx);")
    bodies = bodies.replace("pthread_rwlock_init(&mtx, &attr);", "RELACY_RWLOCK_INIT(&mtx, &attr);")
    if source.stem == "memory_order":
        # The simulator serializes the untracked accumulator. Keep the two
        # native workers' observations separate and sum them after join.
        bodies = bodies.replace("int res;", "RELACY_OBSERVATIONS;")
        bodies = bodies.replace("res = 0;", "RELACY_RESET_OBSERVATIONS;")
        bodies = bodies.replace("res += (v1 == 1 && v2 == 0);", "RELACY_OBSERVE(0, v1 == 1 && v2 == 0);")
        bodies = bodies.replace("res += (v2 == 1 && v1 == 0);", "RELACY_OBSERVE(1, v2 == 1 && v1 == 0);")
        bodies = bodies.replace("2 == res", "2 == RELACY_OBSERVATION_COUNT")
        bodies = bodies.replace("2 != res", "2 != RELACY_OBSERVATION_COUNT")
    if source.stem == "thread_local":
        bodies = bodies.replace("rl::thread_local_var<unsigned> x;", "RELACY_TLS(unsigned, x);")
        bodies = re.sub(r"\b(\w+)\.get\(\$\)", r"RELACY_TLS_GET(\1)", bodies)
        bodies = re.sub(r"\b(\w+)\.set\(([^,\n]+), \$\)", r"RELACY_TLS_SET(\1, \2)", bodies)
        bodies = bodies.replace("RL_ASSERT(false);", "RELACY_ASSERT_EXPECTED(false);")
        bodies = "RELACY_TLS(unsigned, tls_global_test_x);\n" + bodies
    return location_arguments(bodies), "\n".join(registrations), names


def extract(source, upstream_cases):
    if source.suffix == ".hpp":
        return extract_main_cases(source, upstream_cases)
    fixtures, main, driver = source.read_text().partition("\nint main()\n")
    if not main:
        raise SystemExit(f"Unexpected upstream {source.name} layout")

    deadlocks = set(re.findall(
        r"^struct (\w+) : rl::test_suite<\w+, \d+, rl::test_result_deadlock>$", fixtures, re.M
    ))
    registrations = []
    names = set()
    for line in driver.partition("\n}")[0].splitlines():
        if line.startswith(("#if ", "#ifdef ", "#else", "#endif")):
            registrations.append(line)
        elif "CHECK(rl::simulate<" in line:
            call = re.fullmatch(r"\s*CHECK\(rl::simulate<(\w+)>\((?:p|params)?\)\);", line)
            if not call or call[1] in names:
                raise SystemExit(f"Unexpected {source.name} registration: {line}")
            names.add(call[1])
            expected = "deadlock" if call[1] in deadlocks else "complete"
            registrations.append(f"RELACY_CASE({source.stem}, {call[1]}, {expected}, {call[1]})")
    if not names:
        raise SystemExit(f"No case registrations found in {source.name}")

    fixtures = re.sub(r'^#include "(?:\.\./)+relacy/relacy_(?:std|cli)\.hpp"\n', "", fixtures, flags=re.M)
    if source.stem == "atomic_wait_notify":
        fixtures = fixtures.removeprefix("#if __cplusplus >= 202002L\n")
    fixtures = location_arguments(fixtures)
    if source.stem == "cxx11_thread":
        move_back = "a = std::move(b);\n            RL_ASSERT(std::this_thread::get_id() != a.get_id());"
        if fixtures.count(move_back) != 1:
            raise SystemExit("Unexpected upstream thread move fixture")
        fixtures = fixtures.replace(move_back, move_back + "\n            LTEST_JOIN(a);")
    return fixtures, "\n".join(registrations), names


def main():
    cases_path, workloads_path, main_test, *sources = map(Path, sys.argv[1:])
    upstream_cases = set(re.findall(r"^\s*&rl::simulate<(.+?)>\s*,", main_test.read_text(), re.M))
    upstream_cases = {case.replace(" ", "") for case in upstream_cases}
    workloads = []
    registrations = []
    names = set()
    for source in sources:
        fixtures, cases, fixture_names = extract(source, upstream_cases)
        if names & fixture_names:
            raise SystemExit(f"Duplicate case names in {source.name}")
        names.update(fixture_names)
        workloads.append(fixtures)
        registrations.append(cases)
    workloads_path.write_text("\n".join(workloads))
    cases_path.write_text("\n".join(registrations) + "\n")


if __name__ == "__main__":
    main()
