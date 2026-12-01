# Find and maintain an upstream integration

Start in the directory named after the archive in `MODULE.bazel`, for example
[`dp_thread_pool/`](dp_thread_pool) or [`ffmpeg/`](ffmpeg).

```text
projects/<archive>/
  BUILD.bazel             exports the source overlay and project helper files
  upstream.BUILD.bazel     describes sources inside the downloaded archive
  defs.bzl                build recipes and retained test selections
  profiles.json           added concurrency cases, settings and review evidence
  programs.json           additional native/instrumented program descriptions
  concurrency.bzl         generated build data; do not edit by hand
  adapters/               project-specific entry bridges and native engines
```

Metadata, generated data and adapters are present only where needed. Dependencies without test
selections need only the overlay and its export. Revisions, archive checksums and
download options stay in [`MODULE.bazel`](../MODULE.bazel). The
[`review ledger`](../concurrency/review.json) and
[`exclusions`](../concurrency/exclusions.json) remain catalog-wide audit records.
Reusable framework support remains in `frameworks/`; project-specific engines
and bridges live in each project's `adapters/` directory. FFmpeg's FATE tools and
metadata live in `projects/ffmpeg/fate/`, and Redis's serial inventory lives in
`projects/redis/internal_groups.json`.

`upstream.BUILD.bazel` is copied into the **external repository** by Bazel. Its
source paths are relative to the downloaded archive. The adjacent `BUILD.bazel`
exports the overlay and any project helper inputs; it does not declare the
project's test targets. Helpers referenced from root registrations use explicit
labels such as `//projects/boost_sml:adapters/sml_cases.cpp`.

Each `defs.bzl` has one `project_targets()` registration function. The generated
[`projects/defs.bzl`](defs.bzl) index calls those functions from the root package.
This preserves existing target names such as `//:dp_thread_pool_pct` and
`//:ffmpeg_fate_cpu_init_pct`, including references in historical reports and
campaign scripts. Moving files does not rename tests to `//projects/...`.

To change a selection:

1. Read the project's `defs.bzl`; retained suites declare sources, dependencies,
   framework filters and execution settings directly.
2. For added concurrency coverage, edit that project's `profiles.json` and, when
   another executable is required, `programs.json`. Preserve original upstream
   bodies, assertions, worker counts and stress bounds.
3. Run `python3 concurrency/generate.py` from the `bazel/` directory. This
   regenerates
   project-local `concurrency.bzl` files and the project index. Registering a new
   integration also requires its `defs.bzl` and source pin; the generator does
   not infer build recipes.
4. Check generated files with `python3 concurrency/generate.py --check`, and
   format handwritten Bazel files with Buildifier. Run discovery/native controls
   and the affected LTest selections in Docker.

The native and campaign audit tools accept `--profiles projects` for the complete
expansion, `--profiles projects/dp_thread_pool` for one project, or a JSON snapshot
for historical evidence. Export a combined immutable snapshot when needed:

```sh
python3 concurrency/metadata.py --output /tmp/ltest-profiles.json
```

Shared instrumentation and framework adapters live in
[`rules/ltest.bzl`](../rules/ltest.bzl). Native/instrumented pair registration and
expanded-profile registration live in [`rules/concurrency.bzl`](../rules/concurrency.bzl).
The launcher passes JSON configuration to [`rules/launch.py`](../rules/launch.py),
which resolves runfiles and forwards literal arguments without shell parsing.
The existing result classification, scheduler policy and framework validation
remain in [`ltest_runner.py`](../ltest_runner.py).

For a structural change, capture `bazel query //... --output=xml` before and after
inside Docker, then compare the snapshots:

```sh
python3 concurrency/compare_graphs.py /tmp/before.xml /tmp/after.xml
```

The comparison checks all rule names/classes, execution attributes, dependency
inputs and suite membership. It ignores macro source locations/provenance and
exported source-file labels, which naturally move with the layout. The
`--structured-launcher` option permits only the two new private launcher inputs
introduced by the initial migration. When source helpers also move between
packages, pass `--relocations /path/to/relocations.json` with an explicit old-label
to new-label map. Only those exact source labels are normalized; all test settings
and rule identities must still match.
