# Linux man-pages compatibility suite

[Linux man-pages 6.15](https://www.kernel.org/pub/linux/docs/man-pages/man-pages-6.15.tar.xz)
provides 180 marked C programs and three headers. Another 19 unmarked displays
contain a main definition, including a documentation template. [cases.bzl](cases.bzl)
selects 125 of the 199 candidates and records why each remaining entry is skipped.
The extractor checks the complete inventory against the pinned archive.

## GitHub Actions

Select `man-pages` in **Comparison benchmarks**. CI runs only the
unchanged examples, lists failures by seed and retains logs and JSON in
`comparison-man-pages`. CI checks all 125 selected targets and both seeds.
Both `qsort` and `pthread_create` must match native output. Forced unwinds, missing results, infrastructure errors and build
failures also fail the job, except for the known `envz_add` compiler failure.
Other compatibility findings appear in the summary.

## Run locally

From `bazel/`, use the farm image with its installed Clang 19 SDK. The first
command fills a private Bazel cache. The test container runs offline. Keep
`--keep_going` so one compiler failure does not hide other results.

```bash
mkdir -p results/man-pages
farm() {
    docker run --rm --init --network "$1" --cap-drop ALL --pids-limit 512 \
        --ulimit core=0 --user "$(id -u):$(id -g)" -e USER=runner -e HOME=/work \
        -v "$PWD:/workspace:ro" -v "$PWD/results/man-pages:/work" \
        ltest-buildfarm:local --output_user_root=/work/root "${@:2}" \
        --symlink_prefix=/work/bazel- --lockfile_mode=off
}
farm bridge fetch //man-pages:all_examples //man-pages:return_diagnostics
farm none test //man-pages:all_examples //man-pages:return_diagnostics \
    --keep_going --nocache_test_results --test_output=summary \
    --nozip_undeclared_test_outputs --build_event_json_file=/work/corpus.json
python3 man-pages/summarize.py results/man-pages/corpus.json \
    results/man-pages/root/*/execroot/_main/bazel-out/k8-fastbuild/testlogs \
    > results/man-pages/summary.json
```

Failures give Bazel a nonzero exit status. Run the summary even after a failure.
Individual targets include `//man-pages:pthread_create` and
`//man-pages:return_pthread_create`. All targets are manual and outside the
default farm campaign. Six programs use the worker's libbsd implementation of
`errc` with a local declaration.

## Read the results

Each test runs the unchanged native binary once and launches LTest separately
for PCT seeds 1729 and 1730. Each launch has its own temporary directory and
a ten-second timeout. See each target's `test.outputs/` for stdout, stderr,
arguments, exit codes and verdicts. The summary keeps both seeds and separates
build failures from execution failures.

* `all_examples` runs unchanged programs. `PASS` checks completion and stdout,
  normalizing selected addresses, IDs and thread order. File-producing cases
  also compare output bytes. The fmtmsg example compares stderr.
* `STATUS_ONLY` checks completion for variable displays listed in
  [compare.py](compare.py). `NO_BASELINE` means native execution failed.
  A forced unwind or SDK infrastructure failure takes precedence over a
  missing native baseline.
* `return_diagnostics` changes the final unconditional `exit(EXIT_SUCCESS)`
  in main to `return EXIT_SUCCESS` for 108 selected instrumented programs.
  This isolates logical main return from process termination. The native
  reference stays unchanged. Keep these results separate from upstream passes.

Successful comparisons measure observable behavior for these inputs. A function
may execute through the host libc. Establishing model coverage requires checking
the runtime path separately.
