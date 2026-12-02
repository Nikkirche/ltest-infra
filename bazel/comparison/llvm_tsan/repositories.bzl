"""Use the same pinned release for the external targets and native harness."""

_RELEASE = "https://github.com/llvm/llvm-project/releases/download/llvmorg-19.1.7/"

def _llvm_tsan_release_impl(ctx):
    checksums = {}
    for line in ctx.read(ctx.attr._manifest).splitlines():
        digest, archive = line.split("  ", 1)
        checksums[archive] = digest

    if ctx.attr.extract:
        archive = ctx.attr.extract
        ctx.download_and_extract(
            _RELEASE + archive,
            sha256 = checksums[archive],
            stripPrefix = archive[:-len(".tar.xz")],
        )
        ctx.symlink(ctx.attr.build_file, "BUILD.bazel")
        return

    for archive, digest in checksums.items():
        ctx.download(_RELEASE + archive, output = archive, sha256 = digest)
    ctx.symlink(ctx.attr._manifest, "archives.sha256")
    ctx.file("BUILD.bazel", """
package(default_visibility = ["//visibility:public"])
exports_files(["archives.sha256"])
filegroup(name = "archives", srcs = glob(["*.tar.xz"]))
""")

llvm_tsan_release = repository_rule(
    implementation = _llvm_tsan_release_impl,
    attrs = {
        "build_file": attr.label(allow_single_file = True),
        "extract": attr.string(),
        "_manifest": attr.label(
            default = Label("//comparison/llvm_tsan:archives.sha256"),
            allow_single_file = True,
        ),
    },
)
