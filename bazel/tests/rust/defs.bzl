load("//rules:ltest.bzl", "ltest_prebuilt_suite")
load("//rules:rust.bzl", "ltest_cargo_binary")

POSITIVE_CASES = [
    "spawn_join",
    "stack_attributes",
    "mutex",
    "condvar",
    "rwlock",
    "park_unpark",
    "tls",
    "panic_join",
    "mutex_poison",
    "detached",
    "channel",
    "counter_fixed",
]

def rust_tests():
    """Register the local Rust regressions using the shared farm adapter."""
    for instrument in [False, True]:
        ltest_cargo_binary(
            name = "workloads" if instrument else "native_workloads",
            manifest = "workloads/Cargo.toml",
            srcs = native.glob(["workloads/**"], exclude = ["workloads/Cargo.toml"]),
            bin_name = "rust-workloads",
            instrument = instrument,
        )
        ltest_cargo_binary(
            name = "crossbeam" if instrument else "native_crossbeam",
            manifest = "crossbeam/Cargo.toml",
            srcs = native.glob(["crossbeam/**"], exclude = ["crossbeam/Cargo.toml"]),
            bin_name = "ltest-crossbeam-consumer",
            instrument = instrument,
        )

    native_tests = []
    scheduled_tests = []
    for case in POSITIVE_CASES:
        native_name = "native_" + case
        native.sh_test(
            name = native_name,
            srcs = [":native_workloads"],
            args = [case],
            tags = ["manual", "native", "rust"],
        )
        native_tests.append(":" + native_name)

    native.sh_test(
        name = "native_crossbeam_control",
        srcs = [":native_crossbeam"],
        tags = ["manual", "native", "rust"],
    )
    native_tests.append(":native_crossbeam_control")

    for strategy in ["pct", "rr", "random", "tla"]:
        tags = ["rust"] + ([] if strategy == "pct" else ["manual"])
        for case in POSITIVE_CASES:
            ltest_prebuilt_suite(
                name = case,
                binary = ":workloads",
                discovery = ":native_workloads",
                framework = "executable",
                strategies = [strategy],
                rounds = 3,
                app_args = [case] + (["unsupported"] if case == "stack_attributes" else []),
                completion_marker = "RUST-WORKLOAD-COMPLETE:" + case,
                execution_timeout = 20,
                tags = tags,
            )
            scheduled_tests.append(":" + case + "_" + strategy)
        for case, expected in [("deadlock", 4), ("counter_broken", 1)]:
            if case == "counter_broken" and strategy == "tla":
                continue
            ltest_prebuilt_suite(
                name = case,
                binary = ":workloads",
                discovery = ":native_workloads",
                framework = "executable",
                strategies = [strategy],
                rounds = 100 if expected == 1 else 3,
                app_args = [case],
                expected_failure = expected,
                execution_timeout = 20,
                tags = tags,
            )
            scheduled_tests.append(":" + case + "_" + strategy)
        ltest_prebuilt_suite(
            name = "crossbeam_queue",
            binary = ":crossbeam",
            discovery = ":native_crossbeam",
            framework = "executable",
            strategies = [strategy],
            rounds = 10,
            completion_marker = "crossbeam-ok",
            execution_timeout = 20,
            tags = tags,
        )
        scheduled_tests.append(":crossbeam_queue_" + strategy)

    native.test_suite(name = "native", tests = native_tests, tags = ["manual"])
    native.test_suite(name = "all_schedulers", tests = scheduled_tests, tags = ["manual"])
