"""Register unchanged GenMC programs for LTest and paired timings."""

load("//rules:ltest.bzl", "ltest_executable", "ltest_prebuilt_suite")
load(":corpus.bzl", "CORPUS")
load(":litmus.bzl", "LITMUS")

BENCHMARKS = [
    ("load_buffering", "litmus/LB/variants/lb0.c", []),
    ("message_passing", "litmus/MP/variants/mp0.c", []),
    ("two_writers", "litmus/2+2W/variants/2+2W0.c", []),
    ("atomic_increment", "synthetic/inc/variants/inc0.c", ["-DN=4"]),
    ("locked_increment", "synthetic/lockinc/variants/lockinc0.c", ["-DN=4"]),
    ("treiber_stack", "data-structures/treiber-stack/variants/main0.c", []),
    ("big10", "synthetic/big1/variants/big10.c", []),
    ("big10r", "synthetic/big1/variants/big10r.c", []),
    ("big11", "synthetic/big1/variants/big11.c", []),
    ("big12", "synthetic/big1/variants/big12.c", []),
    ("big13", "synthetic/big1/variants/big13.c", []),
    ("big20", "synthetic/big2/variants/big20.c", []),
    ("big20r", "synthetic/big2/variants/big20r.c", []),
    ("big21", "synthetic/big2/variants/big21.c", []),
    ("big22", "synthetic/big2/variants/big22.c", []),
    ("big23", "synthetic/big2/variants/big23.c", []),
    ("fib_bench0", "synthetic/fib_bench/variants/fib_bench0.c", []),
    ("fib_bench0r", "synthetic/fib_bench/variants/fib_bench0r.c", []),
    ("fib_bench1", "synthetic/fib_bench/variants/fib_bench1.c", []),
] + [
    ("lastzero%d_n%d" % (variant, n), "synthetic/lastzero/variants/lastzero%d.c" % variant, ["-DN=%d" % n])
    for variant in [0, 1]
    for n in [5, 10, 15]
] + [
    ("par_length_n%d" % n, "synthetic/par_length/variants/par_length0.c", ["-DN=%d" % n])
    for n in [4, 5, 6, 400, 500, 600]
]

def _build_case(name, source, copts = []):
    ltest_executable(
        name = name,
        srcs = [source],
        deps = ["@genmc_source//:test_bodies", "@genmc_source//:verifier_headers"],
        copts = ["-O0"] + copts,
        strategies = [],
        tags = ["manual"],
    )
    return ":" + name + "_instrumented"

def _case(name, source, copts = []):
    binary = _build_case(name, source, copts)
    ltest_prebuilt_suite(
        name = name,
        binary = binary,
        discovery = binary,
        framework = "executable",
        rounds = 1,
        execution_timeout = 30,
        tags = ["manual"],
    )
    return binary

def _benchmark_ir(name, source, copts):
    ir = name + ".ll"
    headers = "@genmc_source//:lli/runtime-include/c/genmc.h"
    native.genrule(
        name = name + "_genmc_input",
        srcs = [
            source,
            headers,
            "@genmc_source//:runtime_headers",
            "@genmc_source//:test_body_sources",
        ],
        outs = [ir],
        cmd = "clang-19 -O0 -g -fno-discard-value-names -Xclang -disable-O0-optnone " +
              "-I\"$$(dirname \"$(location %s)\")\" %s -S -emit-llvm \"$(location %s)\" -o \"$@\"" %
              (headers, " ".join(copts), source),
        tags = ["manual"],
    )
    return ":" + ir

def _benchmark(name, workloads, extra_args = []):
    native.sh_test(
        name = name,
        size = "large",
        timeout = "eternal",
        srcs = ["benchmark.py"],
        args = [
            "$(rootpath :bin/genmc)",
            "$(rootpath @ltest_sdk//:lib/ltest/libpreload_with_main.so)",
        ] + extra_args + [arg for case, ir, binary in workloads for arg in [
            "--case",
            case,
            "$(rootpath %s)" % ir,
            "$(rootpath %s)" % binary,
        ]],
        data = [
            "//comparison:timing.py",
            ":bin/genmc",
            "@ltest_sdk//:files",
            "@ltest_sdk//:lib/ltest/libpreload_with_main.so",
        ] + [label for _, ir, binary in workloads for label in [ir, binary]],
        tags = ["exclusive", "manual"],
    )

def _corpus_benchmarks(baseline, reused):
    workspace = Label("@genmc_source//:CMakeLists.txt").workspace_root
    workloads = []
    negative = []
    cooking = []
    tests = []
    variants = {}
    for path, flags, reason in CORPUS:
        if reason:
            continue
        key = (path, tuple(flags))
        if key in baseline:
            continue
        source = "@genmc_source//:" + path
        if key in reused:
            name, binary = reused[key]
            opts = flags
        else:
            variant = variants.get(path, 0) + 1
            variants[path] = variant
            prefix = "tests/correct/" if path.startswith("tests/correct/") else "tests/"
            name = path[len(prefix):].replace("/variants/", "/")
            name = "corpus_" + name.replace("/", "_").replace(".", "_") + "_%d" % variant
            opts = ([] if path.endswith(".c") else ["-std=gnu++17"]) + [
                "-I" + workspace + "/" + flag[2:] if flag.startswith("-I") else flag
                for flag in flags
            ]
            binary = _build_case(name, source, opts)
        ir = _benchmark_ir(name, source, opts)
        if path.startswith("tests/wrong/"):
            negative.append((name, ir, binary))
        elif path.startswith("tests/cooking/"):
            cooking.append((name, ir, binary))
        else:
            workloads.append((name, ir, binary))

    batch_size = 12
    for start in range(0, len(workloads), batch_size):
        name = "benchmark_corpus_%d" % (start // batch_size + 1)
        _benchmark(name, workloads[start:start + batch_size], ["--report-only"])
        tests.append(":" + name)
    if negative:
        _benchmark("benchmark_negative", negative, ["--report-only", "--negative"])
        tests.append(":benchmark_negative")
    if cooking:
        _benchmark("benchmark_cooking", cooking, ["--report-only"])
        tests.append(":benchmark_cooking")
    return tests

def register_cases():
    source_root = "@genmc_source//:tests/correct/"
    tests = []
    baseline = []
    reused = {}
    benchmark_sources = {source: True for _, source, _ in BENCHMARKS if source.startswith("litmus/")}

    for path in LITMUS:
        group, variant = path.split("/")
        source = "litmus/" + group + "/variants/" + variant
        if source in benchmark_sources:
            continue
        name = "litmus_" + group + "_" + variant[:-2]
        binary = _case(name, source_root + source)
        reused[("tests/correct/" + source, ())] = (name, binary)
        tests.append(":" + name + "_pct")

    compile_variants = [
        ("litmus_rel_pporf", "litmus/rel-pporf/variants/rel-pporf0.c", "-DUSE_STORE"),
    ] + [("litmus_wrw_n%d" % n, "litmus/wrw/variants/wrw0.c", "-DN=%d" % n) for n in [2, 3, 4]]
    for name, source, flag in compile_variants:
        binary = _case(name, source_root + source, [flag])
        reused[("tests/correct/" + source, (flag,))] = (name, binary)
        tests.append(":" + name + "_pct")

    for name, source, copts in BENCHMARKS:
        binary = _case(name, source_root + source, copts)
        ir = _benchmark_ir(name, source_root + source, copts)
        tests.append(":" + name + "_pct")
        baseline.append((name, ir, binary))

    native.test_suite(name = "ltest", tests = tests, tags = ["manual"])
    _benchmark("benchmark_baseline", baseline)
    native.test_suite(
        name = "benchmark",
        tests = [":benchmark_baseline"] + _corpus_benchmarks(
            {("tests/correct/" + source, tuple(flags)): True for _, source, flags in BENCHMARKS},
            reused,
        ),
        tags = ["manual"],
    )
