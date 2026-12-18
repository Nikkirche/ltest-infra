# Farm operations

All commands run from this repository's `bazel/` directory unless stated otherwise.

## Web interface

An optional [Allure Report pilot](allure.md) adds persistent test reports and
history at `http://localhost:8081/latest/`, using the existing campaign artifacts.
Buildfarm remains the executor. The commands below describe the existing
BuildBuddy interface, which remains available during the pilot.

Campaigns stream build events to the local BuildBuddy service and print a
URL at the start and end of the command. Open that URL, then select a test
target to see its shard/run buttons, individual JUnit cases, test log and
downloadable artifacts. The artifact ZIP also expands into links to each
case log, discovery record and manifest.

For an existing pilot, the normal client command starts BuildBuddy
automatically:

```sh
docker compose run --rm client test --config=campaign //...
```

The UI is at `http://localhost:8080`. Its homepage is a setup page;
bookmark the invocation URLs printed by Bazel. This open-source edition
supports viewing individual invocations; organization-wide history,
trends and the enterprise test grid require the enterprise edition.
Campaigns are launched through the CLI in this pilot. The Executions tab
does not provide a Buildfarm worker dashboard.

BuildBuddy stores invocation metadata, events and its local cache in the
`buildbuddy` Docker volume, with 30-day blob retention. Buildfarm continues
to provide remote execution and Bazel's action cache. The UI fetches test
logs, JUnit reports and artifact ZIPs from Buildfarm over gRPC. Both
BuildBuddy's HTTP and gRPC listeners bind to loopback. Telemetry is disabled.

The `ui` Bazel configuration contains only the build-event service flags.
For commands outside the campaign preset, add `--config=ui` alongside
`--config=remote` to publish their results. With a different host, update
the client endpoints, `app.build_buddy_url` and `--bes_results_url` together.
BuildBuddy's storage and Buildfarm's CAS have independent retention;
artifacts may become unavailable after eviction from their backing stores.

See [BuildBuddy self-hosting](https://www.buildbuddy.io/docs/on-prem/) and
[configuration](https://www.buildbuddy.io/docs/config/).

## Results

JUnit reports and logs are under `bazel-testlogs/`. Each shard's
`test.outputs/outputs.zip` contains its selected case names,
ordinals, strategy, seed, rounds, worker hostname, return codes and full
per-case LTest logs. JUnit failure messages remove terminal controls and
replace XML-invalid characters; the raw log artifacts remain unchanged.
Discovery is XML for doctest/Catch2 and text for
GoogleTest/minitest/Acutest. GoogleTest includes the final native case XML
and checks the console records for every round of a multi-round execution.
Export the logs from the client cache volume:

```sh
docker compose run --rm --entrypoint sh client -c \
  'cp -aL bazel-testlogs results/testlogs'
```

For doctest suites, each exploration round emits XML with the executed case name.
Use those records to check case coverage: doctest 2.4.7's console summary
counts all cases passing the name filter even when `--first`/`--last`
restrict actual execution to one case.

The adapter checks the SDK strategy, seed and success report. Exits 1, 3 and 4
require a matching verified target failure. A native output-oracle mismatch
is reported separately in the manifest. Exit 2, signals, discovery
errors and process startup errors become JUnit errors and fail the Bazel test.
The adapter writes `TEST_INFRASTRUCTURE_FAILURE_FILE` when Bazel provides
it. Empty discovery is an error. Rust negative controls require their exact
expected failure code.

## More workers

The Bazel coordinator uses a 4 GiB maximum Java heap. The full GDB/PCT round
exhausted the earlier 512 MiB heap while stopping; its resumed campaign completed
with the larger limit. This setting is separate from the worker/server Java
heaps and does not change test time budgets.

Each worker reserves up to 8 GiB of disk for its content-addressed cache.
Each worker currently executes two actions at a time, for four slots in
the local pilot. Increase
`worker.executeStageWidth` or add workers using the same image and separate
CAS volumes. Each worker needs a unique reachable gRPC address; the two
local workers use ports 8981 and 8982. On additional hosts, replace the
loopback Redis, server and worker addresses with mutually reachable
addresses and configure client `--remote_executor` accordingly.

The Compose file uses Linux host networking because bridge TCP connections
failed on the pilot host. Redis and the server bind to loopback. This is
an unauthenticated development deployment; workers' gRPC and metrics
listeners must remain on a trusted network. Remote actions share each
worker's container environment. Running untrusted repositories requires
stronger isolation and access control.

SDK files are Bazel action inputs, including the instrumentation plugin.
The client also includes a package/compiler fingerprint in action keys
because the compiler, system libraries and interpreter are preinstalled.
Use identical client/worker images. A production toolchain should pin the
entire execution image or declare a hermetic toolchain.
This pilot does not establish fleet-scale throughput, cross-host
operation, high availability, or failure recovery under worker loss.
The tested versions are Bazel 7.6.1 and Buildfarm 2.17.1. This combination
works but Buildfarm warns that the client's REAPI 2.0 version is deprecated.

```sh
docker compose down
```

This stops the pilot and preserves cache volumes. Adapter checks run with:

```sh
python3 -B -m unittest discover -s tests -v
```
