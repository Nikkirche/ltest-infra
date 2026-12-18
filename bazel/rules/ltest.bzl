"""Compile unchanged upstream tests and let Bazel schedule LTest runs."""

def _ltest_test_impl(ctx):
    executable = ctx.actions.declare_file(ctx.label.name + ".py")
    config = ctx.actions.declare_file(ctx.label.name + ".launch.json")
    paths = [
        ctx.file._runner,
        ctx.file._validation,
        ctx.executable.binary,
        ctx.executable.discovery,
        ctx.file._preload,
    ]
    settings = {
        "runner": ctx.file._runner.short_path,
        "binary": ctx.executable.binary.short_path,
        "discovery": ctx.executable.discovery.short_path,
        "preload": ctx.file._preload.short_path,
        "framework": ctx.attr.framework,
        "strategy": ctx.attr.strategy,
        "case_filter": ctx.attr.case_filter,
        "completion_markers": ctx.attr.completion_markers,
        "upstream_cases": ctx.attr.upstream_cases,
        "upstream_boost_cases": ctx.attr.upstream_boost_cases,
        "app_args": [_application_arg(ctx, arg) for arg in ctx.attr.app_args],
        "oracle": ctx.executable.oracle.short_path if ctx.attr.oracle else None,
        "oracle_args": ctx.attr.oracle_args,
        "output_reference": ctx.file.output_reference.short_path if ctx.file.output_reference else None,
    }
    if ctx.attr.expected_failure:
        settings["expected_failure"] = ctx.attr.expected_failure
    if ctx.attr.completion_marker:
        settings["completion_marker"] = ctx.attr.completion_marker
    ctx.actions.write(config, json.encode(settings))
    ctx.actions.expand_template(
        template = ctx.file._launcher_template,
        output = executable,
        substitutions = {
            "@LAUNCHER@": json.encode(ctx.file._launcher.short_path),
            "@CONFIG@": json.encode(config.short_path),
        },
        is_executable = True,
    )
    runfiles = ctx.runfiles(
        files = paths + [config, ctx.file._launcher] + ctx.files._sdk +
                ctx.files.data + ctx.files.output_reference,
    )
    for target in [ctx.attr.binary, ctx.attr.discovery]:
        runfiles = runfiles.merge(target[DefaultInfo].default_runfiles)
    if ctx.attr.oracle:
        runfiles = runfiles.merge(ctx.attr.oracle[DefaultInfo].default_runfiles)
        runfiles = runfiles.merge(ctx.runfiles(files = [ctx.executable.oracle]))
    return [DefaultInfo(executable = executable, runfiles = runfiles)]

def _application_arg(ctx, argument):
    expanded = ctx.expand_location(argument, targets = ctx.attr.data)
    for file in ctx.files.data:
        if expanded == file.path:
            return {"runfile": file.short_path}
    return {"literal": expanded}

_ltest_test = rule(
    implementation = _ltest_test_impl,
    test = True,
    attrs = {
        "binary": attr.label(executable = True, cfg = "target", mandatory = True),
        "discovery": attr.label(executable = True, cfg = "target", mandatory = True),
        "strategy": attr.string(mandatory = True),
        "framework": attr.string(values = ["acutest", "catch2", "catch2-v2", "doctest", "gtest", "minitest", "executable"], mandatory = True),
        "case_filter": attr.string(mandatory = True),
        "app_args": attr.string_list(),
        "expected_failure": attr.int(default = 0),
        "completion_marker": attr.string(),
        "completion_markers": attr.string_list(),
        "upstream_cases": attr.string_list(),
        "upstream_boost_cases": attr.string_list(),
        "data": attr.label_list(allow_files = True),
        "oracle": attr.label(executable = True, cfg = "target"),
        "oracle_args": attr.string_list(),
        "output_reference": attr.label(allow_single_file = True),
        "_launcher": attr.label(default = "//rules:launch.py", allow_single_file = True),
        "_launcher_template": attr.label(default = "//rules:launch.py.tpl", allow_single_file = True),
        "_validation": attr.label(default = "//:concurrency/validation.py", allow_single_file = True),
        "_runner": attr.label(default = "//:ltest_runner.py", allow_single_file = True),
        "_preload": attr.label(default = "@ltest_sdk//:lib/ltest/libpreload_with_main.so", allow_single_file = True),
        "_sdk": attr.label(default = "@ltest_sdk//:files"),
    },
)

def ltest_cc_library(name, srcs, deps = [], copts = [], **kwargs):
    """Instrument compiled consumer code once for use by multiple test suites."""
    native.cc_library(
        name = name,
        srcs = srcs,
        deps = deps,
        copts = copts + ["-fpass-plugin=$(location @ltest_sdk//:plugin)"],
        additional_compiler_inputs = ["@ltest_sdk//:plugin"],
        **kwargs
    )

def _instrumented_binary(name, srcs, deps, tags = [], copts = [], linkopts = []):
    ltest_cc_library(
        name = name + "_instrumented_objects",
        srcs = srcs,
        deps = deps,
        copts = copts,
        alwayslink = True,
        tags = tags,
        testonly = True,
    )
    native.cc_binary(
        name = name + "_instrumented",
        deps = [":" + name + "_instrumented_objects", "@ltest_sdk//:runtime"],
        linkopts = ["-pthread", "-Wl,--export-dynamic"] + linkopts,
        tags = tags,
        testonly = True,
    )

def _strategies(
        name,
        framework,
        discovery,
        case_filter = "*",
        shard_count = 1,
        rounds = 20,
        strategies = ["pct"],
        app_args = [],
        tags = [],
        binary = None,
        timeout = "moderate",
        data = [],
        oracle = None,
        oracle_args = [],
        output_reference = None,
        execution_timeout = 0,
        expected_failure = 0,
        completion_marker = "",
        completion_markers = [],
        upstream_cases = [],
        upstream_boost_cases = []):
    if rounds < 1:
        fail("rounds must be positive")
    if expected_failure not in [0, 1, 3, 4]:
        fail("expected_failure must be 0, 1, 3, or 4")

    # An empty selection keeps the build available without scheduling tests.
    if len(strategies) != len({s: True for s in strategies}):
        fail("strategies must be unique")
    for strategy in strategies:
        _ltest_test(
            name = name + "_" + strategy,
            binary = ":" + name + "_instrumented" if binary == None else binary,
            discovery = discovery,
            framework = framework,
            strategy = strategy,
            case_filter = case_filter,
            args = ["--rounds=%d" % rounds] + (["--execution-timeout=%d" % execution_timeout] if execution_timeout else []),
            app_args = app_args,
            expected_failure = expected_failure,
            completion_marker = completion_marker,
            completion_markers = completion_markers,
            upstream_cases = upstream_cases,
            upstream_boost_cases = upstream_boost_cases,
            data = data,
            oracle = oracle,
            oracle_args = oracle_args,
            output_reference = output_reference,
            shard_count = shard_count,
            size = "medium",
            timeout = timeout,
            tags = tags,
        )

def ltest_prebuilt_suite(name, binary, discovery, framework, **kwargs):
    """Reuse compiled programs for another workload or scheduling profile."""
    _strategies(name, framework, discovery, binary = binary, **kwargs)

def ltest_doctest(
        name,
        srcs,
        deps,
        case_filter = "*",
        shard_count = 1,
        rounds = 20,
        strategies = ["pct"],
        tags = [],
        discovery_deps = None):
    """One registration per executable; discover individual cases at runtime."""
    native.cc_binary(
        name = name + "_discovery",
        srcs = srcs,
        deps = deps if discovery_deps == None else discovery_deps,
        linkopts = ["-pthread"],
        tags = tags,
        testonly = True,
    )
    _instrumented_binary(name, srcs, deps, tags = tags)
    _strategies(
        name,
        "doctest",
        ":" + name + "_discovery",
        case_filter = case_filter,
        shard_count = shard_count,
        rounds = rounds,
        strategies = strategies,
        tags = tags,
    )

def ltest_executable(
        name,
        srcs,
        deps,
        rounds = 20,
        strategies = ["pct"],
        app_args = [],
        tags = [],
        framework = "executable",
        copts = [],
        linkopts = []):
    """Run a standalone upstream assertion-based test executable unchanged."""
    if framework not in ["executable", "catch2-v2"]:
        fail("standalone framework must be executable or catch2-v2")
    _instrumented_binary(name, srcs, deps, tags = tags, copts = copts, linkopts = linkopts)
    _strategies(
        name,
        framework,
        ":" + name + "_instrumented",
        rounds = rounds,
        strategies = strategies,
        app_args = app_args,
        tags = tags,
    )

def ltest_minitest(
        name,
        srcs,
        deps,
        case_filter = "*",
        shard_count = 1,
        rounds = 20,
        strategies = ["pct"],
        app_args = []):
    """Discover existing moodycamel minitest cases without executing them."""
    native.cc_binary(
        name = name + "_discovery",
        srcs = srcs,
        deps = deps,
        linkopts = ["-pthread"],
        testonly = True,
    )
    _instrumented_binary(name, srcs, deps)
    _strategies(
        name,
        "minitest",
        ":" + name + "_discovery",
        case_filter = case_filter,
        shard_count = shard_count,
        rounds = rounds,
        strategies = strategies,
        app_args = app_args,
    )

def _framework_suite(
        name,
        framework,
        srcs,
        deps,
        case_filter = "*",
        shard_count = 1,
        rounds = 20,
        strategies = ["pct"],
        tags = [],
        discovery_deps = None,
        timeout = "moderate"):
    native.cc_binary(
        name = name + "_discovery",
        srcs = srcs,
        deps = deps if discovery_deps == None else discovery_deps,
        linkopts = ["-pthread"],
        tags = tags,
        testonly = True,
    )
    _instrumented_binary(name, srcs, deps, tags = tags)
    _strategies(
        name,
        framework,
        ":" + name + "_discovery",
        case_filter = case_filter,
        shard_count = shard_count,
        rounds = rounds,
        strategies = strategies,
        tags = tags,
        timeout = timeout,
    )

def ltest_gtest(name, srcs, deps, **kwargs):
    """Discover and shard upstream GoogleTest cases with native framework code."""
    _framework_suite(name, "gtest", srcs, deps, **kwargs)

def ltest_acutest(name, srcs, deps, **kwargs):
    """Discover Acutest cases and require one native TAP result per round."""
    _framework_suite(name, "acutest", srcs, deps, **kwargs)

def ltest_catch2(name, srcs, deps, **kwargs):
    """Discover Catch2 v3 cases and select one using its native shard options."""
    _framework_suite(name, "catch2", srcs, deps, **kwargs)
