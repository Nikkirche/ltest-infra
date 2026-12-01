# Allure Report pilot

Bazel and Buildfarm still build and distribute test/seed actions. The optional
Allure Report 3.33.0 container imports their existing JUnit reports, manifests
and logs. It does not run tests or change upstream bodies. BuildBuddy remains
available while the new reporting path is evaluated.

## Run a campaign and open its report

Run these commands from this repository's `bazel/` directory. The reporting image
is separate from the compiler/worker image and does not require Node.js on the host.

```sh
docker compose build allure
mkdir -p results
docker compose run --rm client test --config=campaign --config=report \
  //:taskflow_workers_pct \
  --build_event_json_file=results/allure-pilot-1.events.json
```

Generate the report after Bazel exits, including when tests fail. `--config=report`
downloads remote outputs into the client's cache; `allure` mounts that same cache
read-only, so the `bazel-testlogs` symlink resolves inside the container.

```sh
docker compose run --rm allure generate --name pilot-1 \
  --events results/allure-pilot-1.events.json --testlogs bazel-testlogs \
  --projects projects --revision "$(git rev-parse HEAD)"
docker compose up -d allure
```

Open <http://localhost:8081/latest/>. The report store at
<http://localhost:8081/> lists saved campaigns. The service binds to loopback.
Generation succeeds even when the report contains failed or broken results;
retain Bazel's exit status when automating campaign execution.

For history, run a second campaign with a different events filename, then import
it with a new name such as `pilot-2`. Pass `--nocache_test_results` to Bazel when
new exploration is intended. Cached results are explicitly marked in Allure;
importing them does not establish that another execution occurred.

Each name and Bazel invocation UUID can be imported once. Allure results,
attachments, generated HTML, source BEP and cumulative `history.jsonl` live in
the Compose `allure` volume. The `latest` link updates after successful report
generation. Generation is serialized, and failed imports leave history intact.
`docker compose down` preserves reports; deleting the volume removes them.

## Import saved campaigns

Provide the original JSON build-event file and a complete exported copy of that
campaign's `bazel-testlogs` tree. Keep package, target, run, shard and attempt
directories intact. For example, export it immediately after execution:

```sh
docker compose run --rm --entrypoint sh client -c \
  'cp -aL bazel-testlogs results/pilot-1-testlogs'
docker compose run --rm allure generate --name saved-pilot-1 \
  --events results/allure-pilot-1.events.json \
  --testlogs results/pilot-1-testlogs --revision ORIGINAL_REVISION
```

Use this instead of the earlier import command for the same invocation. The
importer performs no network fetches. For `bytestream://` artifacts it verifies
the SHA-256 digest and length recorded in BEP. For `file://` artifacts it resolves
the exact exported run/shard/attempt path; these URIs carry no content digest.
Do not combine a saved BEP file with newer artifacts at the same file paths.

`--revision` records provenance without splitting test history by revision.
Supply the revision corresponding to the input campaign; it defaults to
`unspecified`, rather than guessing from the checkout. `--projects` optionally
provides explicit repository grouping from matching `profiles.json` metadata.
Targets without that metadata group by Bazel package. Preserve historical
metadata alongside historical campaigns when repository grouping matters.

## Result semantics

For scheduled LTest actions:

- Exit 0 maps to **Passed**, or **Skipped** when JUnit records a skip.
- Exits 1, 3 and 4 map to **Failed** with assertion/output-oracle, nonlinear
  history and deadlock diagnostics respectively. These remain reported failures,
  not independently diagnosed upstream bugs.
- Other exits, signals, timeouts, missing/corrupt artifacts, mismatched evidence,
  build/setup errors and unfinished campaigns map to **Broken**.
- Existing expected-failure tests retain the adapter's result. Their expected
  failure code is visible as a parameter; the importer does not reinterpret it.

Native controls tagged `native` in Bazel use their verified JUnit and Bazel
completion status. They do not need an LTest manifest or exploration seed.
An artifact ZIP is verified and attached when the native action supplies one.
Their repeated Bazel runs remain distinct in the report. For historical BEP
without these tags, pass `--native-target //package:label` once per known native
target. Unmarked actions still require the full LTest evidence contract; a
missing manifest never selects native handling automatically.

Each result includes the raw case log, available framework/oracle output,
discovery data, JUnit report and original artifact ZIP. Logs retain their original
bytes. Replay information remains exactly what the existing artifacts contain;
the reporter does not synthesize replay files or a rerun button.

Test identity includes the Bazel label, case name and discovery ordinal, with
strategy, seed, rounds, application arguments and expected-failure policy as
variant parameters. Different seeds are distinct results, not
retries that can hide an earlier failure. Revision, worker, shard, run, attempt,
campaign UUID, raw Bazel configuration checksum and cache state are excluded from
history identity. Duplicate case
names remain distinct by ordinal; changing discovery order starts new identities
for affected cases. Bazel retries of the same variant appear as retries.

Case durations come from JUnit. Their timestamps are reconstructed sequentially
from the BEP action start; cached artifacts retain recorded timings. Allure is
the test-results view; worker utilization and queue monitoring remain separate.

The report store must remain available for links to prior reports. If hosting
elsewhere, pass `--base-url https://reports.example.org` during generation and
adjust the serving address/port separately. The default URL is
`http://localhost:8081`.

See the upstream [installation](https://allurereport.org/docs/v3/install/),
[result format](https://allurereport.org/docs/how-it-works-test-result-file/)
and [history](https://allurereport.org/docs/history-and-retries/) documentation.
