# Expand concurrency coverage across the existing catalog

This audit is **in progress**. All 200 retained project archives were checked
against their pinned SHA-256 and inventoried: 21,203 test/helper source files,
including 2,990 candidate files with worker, execution or synchronization signals.
The scanner includes comments/declarations and misses some indirect worker
creation; these counts do not establish concurrency or coverage completeness.

[Project-local profile metadata](../projects/README.md) records original sources, source
review, exact native case names, observed worker creations and execution bounds.
Selection-specific exclusion reasons live beside each project's registrations in
`defs.bzl`, including serial cases, disabled threaded sections and unsupported
harness requirements. Raw review and inventory output belongs under `results/`.

## Current expansion

There are 212 additional default PCT profiles selecting 4,177 original native cases/groups
across 55 existing projects. A whole standalone upstream harness counts as one
case; its internal checks are not counted as separate JUnit cases. This does not
count the earlier FFmpeg expansion or any retained project selections.

Docker native controls verified 4,175 passing cases/groups with worker creations
observed. Two additional cases/groups have known failing native baselines: the intermittent
ConcurrentQueue fuzz mode and a TaskManager ordering case, recorded below. Each new profile uses
PCT seeds 1729/1730 and one exploration round per
case and seed. Original worker counts, loop bounds, assertions and test bodies
remain unchanged. Most profiles have a 60-second execution budget per case and
usually four cases per shard. Bazel limits a profile to 50 shards; the largest
profiles therefore have up to seven cases per shard, within the outer test
timeout. Original long concurrencpp timer steps have
840-second budgets and one case per shard; the constructor retains its original
20-second wait, 1,024 timers and five-minute wait.

Run the expansion using the existing farm:

```sh
docker compose run --rm client test --config=campaign \
  --keep_going --remote_timeout=1800 //:expanded_concurrency_tests
```

The user requested broad enabled coverage, including currently failing tests.
These profiles are therefore enabled while investigation continues. A native
pass establishes the adapter and upstream baseline; it does not establish that
the PCT campaign passes or that an observed failure is an upstream bug.

## Native failures retained for investigation

The unchanged ConcurrentQueue `completely_random` fuzz mode uses upstream's
bounded `--seed 0x56e5` option and all 100 original iterations. Its first probed
native control aborts at `ImplicitProducer::get_block_index_index_for_index`.
The same binary also fails without any preload or LTest instrumentation:
20 probe-free Docker repetitions produced 5 aborts, 2 segfaults and 13 passes;
one abort contains the same original queue assertion, and others report heap
corruption. This establishes an intermittent native baseline failure, without
attributing it yet to product, compiler or fuzz-harness code. The seed and all
original bounds remain enabled; passing reruns do not replace the failing record.

TaskManager's original `SchedulerTest.scheduleMultipleUnOrderedSequentially`
expects `n == 1` but observed `n == 9` in its native control. All five probe-free
Docker reruns also fail. The helper obtains a fresh clock origin for each
microsecond-delay task; timing, product or test-harness attribution remains
unresolved. Its assertion and schedule stay enabled in a separate profile,
without converting the failed baseline into a native pass.

The native auditor verifies the expected failure's exact status/diagnostic and
reads separate probe-free reproduction evidence. Its report distinguishes this
two failures from the 4,175 native passes. Fuzz successes require both the original
100-iteration startup marker and the selected kind's completion marker. Atomic
Queue's whole stress harness additionally requires XML reporting all 16 original
stress type variants passed, with zero failed cases/assertions.

## Validation so far

Completed batches audited so far cover 148 profiles, 966 original cases/groups
and 1,932 case/seed attempts in 660 remote actions. The artifact audit checked all
3,026 BEP output hashes/sizes, exact case names, both seeds, rounds, arguments and
shard coverage. Successful framework reports were checked for actual execution
and completion; discovery counts alone were not used as passing evidence.

| Outcome | Case/seed attempts |
| --- | ---: |
| Passed, complete report | 1057 |
| Reported assertion failure | 47 |
| Reported deadlock | 3 |
| Execution budget expired, incomplete | 758 |
| Child crash/abort, infrastructure | 67 |

Twelve crash/abort outcomes belong to libuv's additional thread/condvar cases;
other infrastructure crashes include Boost.Sync/Signals2, timer, MDC and Eventpp
selections. Examples include a child signal 11 in the multiple-event-loop test and
an abort after `condvar_4` receives `UV_ETIMEDOUT`. These are infrastructure
outcomes, not confirmed libuv bugs. Abseil's notification case fails an elapsed
time assertion; spdlog's periodic flush observes zero flushes instead of one;
YAMC's phasing cases fail step-order checks. These depend on timing/model
behavior and require diagnosis before upstream attribution. DP pool cases also
report scheduling assertions/deadlocks. All remain visible and enabled.

Further Xenium, Taskflow, queue, executor and synchronization campaigns are running. The
interrupted first Taskflow probe is superseded: final Taskflow adapters compile
the exact vendored doctest engine natively and instrument only consumer bodies
and a small entry bridge. Native rechecks caught and fixed comma-containing
SPSC names broadening a doctest filter; the final filter selects exactly the two
producer/consumer cases. Concurrencpp adapters expose original tester steps
individually; their generator rejects unrecognized setup in the original main.
The complete default Taskflow CPU selection and supported task-priority mode
have passing native controls. Duplicate original subflow test names retain their
separate source locations, which the campaign auditor checks. Utility worker
declarations commented out upstream are excluded. LibGuarded selections also
retain all original template variants; comma-containing names use the native
framework's escaping and exact XML completion checks.
All 31 existing Docker adapter checks pass after the SML selector extension.

## Reproduce and audit

From this repository's `bazel/` directory, generate project-local Starlark and the
registration index
from reviewed `projects/<archive>/profiles.json` and `programs.json` metadata:

```sh
python3 concurrency/generate.py
python3 concurrency/generate.py --check
```

`concurrency/inventory.py` accepts a workspace and the Docker repository-cache
content-addressable directory. It checks every archive before scanning sources.
`concurrency/native_controls.py` discovers and runs original cases with a native
pthread-creation probe, retaining stdout, stderr, framework reports and per-case
worker counts. The default timeout follows each profile's execution budget.
Use `--timeout` to override it. Profiles containing reviewed case names reject
discovery changes before running cases.
The native/audit tools accept `--profiles projects` for all profiles, an individual
project directory, or an immutable JSON snapshot. Export aggregate metadata with
`python3 concurrency/metadata.py --output /tmp/ltest-profiles.json` when needed.

`concurrency/audit_campaign.py` takes completed BEP event files, downloaded testlog
directories, profile metadata and an output path. It verifies artifact digests,
complete native/framework case coverage, execution bounds and classifications.
It expects every profile supplied through `--profiles`. For a partial campaign
repeat `--target //:name_pct` for each selected target. Each event file must
include its Bazel completion event and agree with the reported case results.
It rejects missing cases, unexpected serial cases, retries, skips and corrupted
artifacts. Raw evidence belongs in ignored
`results/verified-campaigns/all-concurrency-tests/`.
`concurrency/audit_native.py` independently rereads raw native reports and worker
events, checking the reviewed cases and source locations rather than trusting
stored pass flags alone.

The default project campaign has 473 profiles / 3,722 two-seed shard actions.
Configured counts include currently failing and incomplete selections.
