"""Pinned ffmpeg build recipes and original upstream test selections.

Called from the root package to preserve existing //: target names.
"""

load("//projects/ffmpeg:fate/ffmpeg_cases.bzl", "FFMPEG_CASES", "FFMPEG_PROGRAMS")
load("//rules:ltest.bzl", "ltest_cc_library", "ltest_executable", "ltest_prebuilt_suite")
load("//rules:upstream_build.bzl", "upstream_build")

def project_targets():
    """Register this project without changing upstream workloads."""
    native.cc_library(
        name = "ffmpeg_uuid_native_library",
        srcs = ["@ffmpeg//:libavutil/uuid.c", "@ffmpeg//:libavutil/avstring.c"],
        deps = ["@ffmpeg//:headers"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        testonly = True,
    )

    ltest_cc_library(
        name = "ffmpeg_uuid_library",
        srcs = ["@ffmpeg//:libavutil/uuid.c", "@ffmpeg//:libavutil/avstring.c"],
        deps = ["@ffmpeg//:headers"],
        copts = ["-ffunction-sections", "-fdata-sections", "-fvisibility=hidden"],
        testonly = True,
    )

    ltest_executable(
        name = "ffmpeg_uuid",
        srcs = ["@ffmpeg//:libavutil/tests/uuid.c"],
        deps = ["@ffmpeg//:headers", ":ffmpeg_uuid_library"],
        rounds = 1,
        framework = "executable",
        app_args = [],
        tags = ["manual", "serial"],
    )

    native.cc_binary(
        name = "ffmpeg_uuid_native",
        srcs = ["@ffmpeg//:libavutil/tests/uuid.c"],
        deps = ["@ffmpeg//:headers", ":ffmpeg_uuid_native_library"],
        testonly = True,
        tags = ["manual"],
    )

    native.cc_binary(name = "fate_base64", srcs = ["@ffmpeg//:tests/base64.c"], testonly = True)
    native.cc_binary(name = "fate_tiny_psnr", srcs = ["@ffmpeg//:tests/tiny_psnr.c"], deps = ["@ffmpeg//:headers"], linkopts = ["-lm"], testonly = True)
    native.sh_binary(
        name = "ffmpeg_fate_oracle",
        srcs = ["//projects/ffmpeg:fate/fate_oracle.sh"],
        data = ["//projects/ffmpeg:fate/fate_oracle.py", "@ffmpeg//:tests/fate-run.sh", "@ffmpeg//:tests/md5.sh", ":fate_base64", ":fate_tiny_psnr"],
        testonly = True,
    )
    # Register only the four reviewed concurrent FATE workloads; serial
    # product cases and native source/code-generation checks stay excluded.
    for mode in ["native", "instrumented"]:
        prefix = "coverage/ffmpeg/" + mode + "/"
        upstream_build(
            name = "ffmpeg_programs_" + mode,
            sources = ["@ffmpeg//:coverage_sources"],
            makefile = "@ffmpeg//:Makefile",
            outs = [prefix + program for program in FFMPEG_PROGRAMS],
            output_prefix = prefix,
            instrumented = mode == "instrumented",
            testonly = True,
        )
        for program in FFMPEG_PROGRAMS:
            native.genrule(
                name = "ffmpeg_binary_" + program.replace("/", "_") + "_" + mode,
                srcs = [":" + prefix + program],
                outs = ["coverage/launch/" + mode + "/" + program],
                cmd = "cp $< $@ && chmod +x $@",
                executable = True,
                testonly = True,
            )
    for case in FFMPEG_CASES:
        binary = ":ffmpeg_binary_" + case["program"].replace("/", "_")
        ltest_prebuilt_suite(
            name = case["name"],
            binary = binary + "_instrumented",
            discovery = binary + "_native",
            framework = "executable",
            rounds = 1,
            app_args = case["app_args"],
            data = case["data"],
            oracle = ":ffmpeg_fate_oracle",
            oracle_args = case["oracle_args"],
            output_reference = case["output_reference"],
            timeout = "long",
            execution_timeout = 840,
        )
    native.test_suite(name = "ffmpeg_fate_tests", tests = [":" + case["name"] + "_pct" for case in FFMPEG_CASES])

    native.sh_test(
        name = "ffmpeg_native_fate_controls",
        srcs = ["//projects/ffmpeg:fate/native_fate_controls.sh"],
        data = ["//projects/ffmpeg:fate/native_fate_controls.py", "//projects/ffmpeg:fate/ffmpeg_controls.json", ":ffmpeg_fate_oracle", ":ffmpeg_programs_native"] + [case["output_reference"] for case in FFMPEG_CASES if case["output_reference"]] + {datum: True for case in FFMPEG_CASES for datum in case["data"]}.keys(),
        size = "medium",
        tags = ["native"],
        timeout = "long",
    )
