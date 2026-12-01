# FFmpeg and Redis concurrency coverage

The default selection runs concurrent workloads. Single-threaded correctness,
SIMD and benchmark programs are inventoried without registering farm tests.
Repository revisions and archive hashes remain unchanged.

## Enabled upstream workloads

All four programs retain their original bodies, assertions, loop bounds,
reference computations and worker counts. Each has one PCT round at seeds 1729
and 1730. Thread counts below are successful native `pthread_create` calls over
the whole executable, including workers started inside product libraries.

| Profile | Upstream program | Native worker creations | Original workload |
| --- | --- | ---: | --- |
| `ffmpeg_fate_cpu_init_pct` | `libavutil/tests/cpu_init.c` | 2 | Concurrent initialization and comparison of CPU flags |
| `ffmpeg_fate_api_threadmessage_pct` | `tests/api/api-threadmessage-test.c` | 12 | Queue capacity 3; 10 senders, 2 receivers; original send/receive bounds `30 50` and `20 40` |
| `ffmpeg_fate_fifo_muxer_tst_pct` | `libavformat/tests/fifo_muxer.c` | 4 | Original muxer worker, recovery and overflow tests; original FATE golden output |
| `ffmpeg_fate_sws_unscaled_threaded_pct` | `libswscale/tests/unscaled_threaded.c` | 18,000 cumulative | All source/destination formats, heights and both APIs; original 2/3/7/16-thread conversions and single-thread reference computations; original golden output |

The scaler count is cumulative across repeated pool creation, not 18,000
simultaneous workers. A source audit followed by a native thread interposer
confirmed these workloads. Two API candidates, FLAC and HEVC bitstream filtering,
created no workers in their actual native runs and were excluded.

`ffmpeg_fate_tests` selects precisely these four profiles.
`ffmpeg_native_fate_controls` runs their native counterparts and the original
FATE output comparisons. Deliberately wrong output must return 1; a missing
reference must return infrastructure status 2. Native helpers and host generators
remain native; consumer C/C++ implementation and test bodies receive the LLVM
pass. Assembly retains the upstream build and executes natively.

## Serial inventory and Redis boundary

[ffmpeg_inventory.json](../projects/ffmpeg/fate/ffmpeg_inventory.json) inventories 255
self-contained product cases from the configured FATE graph and standalone
regressions. Only the four workloads above have `enabled: true`. The other
programs are not part of either default test suite or the build manifest.
Four source/code-generation checks are recorded separately in
[ffmpeg_native_checks.json](../projects/ffmpeg/fate/ffmpeg_native_checks.json).

[redis_groups.json](../projects/redis/internal_groups.json) records all 26 original internal
C groups. Their dispatch in `src/server.c` returns before server worker
initialization. These serial groups have no newly registered LTest or native
control targets. Redis remains eligible as a concurrent server, but this audit
does not establish concurrency coverage of its server, Tcl, replication,
cluster or Sentinel suites. Those require a server/driver integration.

The older `ffmpeg_uuid_pct` and `redis_crc64_pct` smoke labels are retained with
`manual, serial` tags, so ordinary `//...` campaigns do not run them. Other
projects' existing selections are outside this audit.

## Build and execution contracts

The full software configuration uses Clang 19, NASM, GPL/version3 components,
no optional external-library autodetection, and no CLI programs or hardware
fixtures. `import_ffmpeg_fate.py` imports the original `make -n V=1 fate`
commands and the explicitly selected standalone FIFO muxer recipe. It preserves
arguments, references and fixture contents, then applies the concurrency
selection. The build manifest contains four executables.

The original Makefiles build the native and instrumented artifacts once in the
Docker coordinator (`UpstreamBuild`); Bazel schedules test/seed actions on the
workers. This avoids applying the worker's ordinary compilation budget to a
whole upstream Make invocation. All SDK/compiler inputs remain declared.

The LLVM plugin lowers the original C `main` to `test_main`, preserving implicit
return-zero semantics. Entry objects are renamed after compilation, and a native
output bridge exports `test_main` inside the scheduled child. This preserves
original source bodies and keeps scheduler diagnostics outside captured stdout.
Stderr remains a separate artifact. Successful LTest completion is required
before the native FATE oracle is applied to each completed round.

New workload processes have an 840-second budget inside Bazel's long test
budget. The native supervisor terminates the entire process group, including
fresh-child attempts, then leaves time to publish logs, XML and infrastructure
classification. No workload loop or worker count is shortened. The runner
regression verifies that a timed-out child cannot remain running or become a
reported target assertion failure.

`stack_compatibility_pct` separately checks large frames in the entry task and
a pthread worker. Fibers now reserve an 8 MiB guarded stack, matching the usual
Linux pthread budget. Untouched pages remain demand-paged. The old 1 MiB stack
failed the regression at both seeds; the new stack passes both.

## Validation record

The final native controls pass all four original programs and FATE comparisons,
including the deliberately wrong-output and missing-reference controls. CPU
initialization and API thread messages pass PCT at seeds 1729 and 1730.

The FIFO muxer passes at seed 1730, including its original golden output. At
seed 1729 its original overflow/drop test returns `AVERROR_BUG`: six writes
exceed the original 150 ms limit (`fifo_muxer.c:280`). Its worker sleeps in
10 ms increments while the target uses `av_gettime_relative()` to measure real
elapsed time. LTest currently leaves clock reads and sleeps native; a native
sleep blocks all target fibers in that child, and instrumentation adds elapsed
time too. The observed timing violation is a runtime compatibility failure,
not established evidence of an upstream FIFO correctness bug. The profile
stays enabled with its original assertion, bounds and worker count. Resolving
this requires a coherent scheduler-owned clock/sleep model; changing the
upstream threshold would conceal the incompatibility.

The full threaded scaler exceeds its 840-second execution budget at both
seeds. Its native control finishes in about 1.15 seconds. Both instrumented
children consume CPU during the attempt, but neither completes a round or
reaches the output comparator. The recorded result is infrastructure timeout
124 with a JUnit error, not success or a detected target deadlock. Its original
18,000 cumulative worker creations and conversion loops remain intact. Runtime
scalability and scheduling progress still need diagnosis; the native/control
timing difference alone does not identify the cause.

In total, the final selected campaign and native control contain 11 JUnit
invocations: eight passes, one timing failure and two infrastructure timeouts.
The two stack-regression passes are cached from the rebuilt SDK; all eight
FFmpeg seed actions and the four-program native-control action execute fresh.
The earlier stack regression also passes freshly at both seeds. All 33 final
artifact SHA-256 digests and lengths match the build-event records. Manifests
confirm seeds 1729/1730, one round, original arguments and native comparisons
for completed successful programs. All 31 Docker adapter checks pass.



Earlier exploratory controls covered all 255 FFmpeg product cases and all 26
Redis internal groups natively before the concurrency-only decision. Six
Checkasm selections had no CPU implementation comparisons and were recorded as
skips, not meaningful passing coverage. Those serial selections are now removed
from the default declarations. Early instrumented adapter failures and farm
heartbeat/requeue failures are superseded probes, not upstream bug findings.

Current results, raw reports, event streams and integrity checks are recorded in
`results/verified-campaigns/ffmpeg-redis-coverage/`. The
[campaign](http://localhost:8080/invocation/1c356e93-520f-4ff4-a228-2ddcd202a5d0)
includes the retained failures. No full-catalog campaign is claimed.
