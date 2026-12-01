"""Cargo builds against the Rust toolchain and LTest installed in the image."""

def ltest_cargo_binary(name, manifest, srcs, bin_name, instrument = True):
    """Let Cargo build normally; Bazel owns inputs, outputs, and caching."""
    environment = "env -u RUSTFLAGS -u CARGO_ENCODED_RUSTFLAGS"
    if not instrument:
        environment = "env -u RUSTFLAGS CARGO_ENCODED_RUSTFLAGS="
    native.genrule(
        name = name,
        srcs = srcs + [
            manifest,
            "@ltest_sdk//:files",
            "@ltest_sdk//:rust_files",
            "@ltest_sdk//:rust/config.toml",
        ],
        outs = [name + ".bin"],
        executable = True,
        testonly = True,
        cmd = """
set -eu
work=$$(mktemp -d)
trap 'rm -rf "$$work"' EXIT
%s CARGO_HOME="$$work/home" cargo \
  --config "$(location @ltest_sdk//:rust/config.toml)" \
  build --frozen --manifest-path "$(location %s)" --bin %s \
  --target-dir "$$work/target"
cp "$$work/target/x86_64-unknown-linux-gnu/debug/%s" "$@"
""" % (environment, manifest, bin_name, bin_name),
    )
