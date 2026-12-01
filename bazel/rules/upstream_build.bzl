"""Build full upstream programs once in the Docker coordinator.

Large Make invocations exceed the workers' ordinary compilation budget. Their
outputs remain Bazel artifacts; test/seed actions execute on the farm workers.
"""

def _upstream_build_impl(ctx):
    arguments = [
        ctx.file.builder.path,
        "ffmpeg",
        "--source",
        ctx.file.makefile.dirname,
        "--output",
        ctx.bin_dir.path + "/" + ctx.attr.output_prefix,
        "--manifest",
        ctx.file.manifest.path,
    ]
    if ctx.attr.instrumented:
        arguments += ["--plugin", ctx.file.plugin.path, "--runtime", ctx.file.runtime.path]
    ctx.actions.run(
        executable = "/usr/bin/python3",
        arguments = arguments,
        inputs = ctx.files.sources + ctx.files.sdk + [ctx.file.builder, ctx.file.manifest, ctx.file.makefile, ctx.file.plugin, ctx.file.runtime],
        outputs = ctx.outputs.outs,
        use_default_shell_env = True,
        execution_requirements = {"no-remote-exec": "1"},
        mnemonic = "UpstreamBuild",
        progress_message = "Building pinned FFmpeg programs (%s)" % ("instrumented" if ctx.attr.instrumented else "native"),
    )
    return [DefaultInfo(files = depset(ctx.outputs.outs))]

upstream_build = rule(
    implementation = _upstream_build_impl,
    attrs = {
        "sources": attr.label_list(allow_files = True),
        "makefile": attr.label(allow_single_file = True, mandatory = True),
        "builder": attr.label(allow_single_file = True, default = "//projects/ffmpeg:fate/build_ffmpeg_tests.py"),
        "manifest": attr.label(allow_single_file = True, default = "//projects/ffmpeg:fate/ffmpeg_manifest.json"),
        "plugin": attr.label(allow_single_file = True, default = "@ltest_sdk//:plugin"),
        "runtime": attr.label(allow_single_file = True, default = "@ltest_sdk//:lib/ltest/libruntime.so"),
        "sdk": attr.label(default = "@ltest_sdk//:files"),
        "instrumented": attr.bool(),
        "output_prefix": attr.string(mandatory = True),
        "outs": attr.output_list(mandatory = True),
    },
)
