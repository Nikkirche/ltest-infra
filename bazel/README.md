# LTest test farm

Bazel builds pinned upstream C/C++ tests and local Rust regressions, then runs
them with LTest in Docker.
Buildfarm distributes test/seed actions; BuildBuddy displays results, with an
optional [Allure Report pilot](docs/allure.md) for saved reports and history. Original
upstream test bodies, assertions, worker counts and loop bounds are preserved.

Start with the [integration layout guide](projects/README.md). Each project has
its own build recipe, source overlay and test selections under `projects/`.
Shared LTest rules live in `rules/`; reusable test-framework support lives in
`frameworks/`. Inventory and campaign auditing tools live in `concurrency/`;
temporary debug probes and raw attempts belong under ignored `results/`.

The current catalog has 200 project rows and 217 pinned source archives,
including framework/helper dependencies. Its 473 default project PCT profiles
schedule 3,722 two-seed shard actions. These are configured counts, including
currently failing or incomplete selections; they are not passing totals.
See the [catalog](docs/catalog.md) and [coverage audit](docs/concurrency-coverage.md).

The opt-in [Linux man-pages suite](man-pages/README.md) compares standalone C
examples with native execution and records per-seed LTest failures.

## Run

From this repository's `bazel/` directory, select a compatible LTest source
checkout with the installable SDK. The checkouts can be in separate locations:

```sh
export LTEST_SOURCE_DIR=/absolute/path/to/LTest
git -C "$LTEST_SOURCE_DIR" submodule update --init --recursive -- third_party/boost_context
if [ -f "$LTEST_SOURCE_DIR/cmake/BuildSyscallIntercept.cmake" ]; then
  git -C "$LTEST_SOURCE_DIR" submodule update --init --recursive -- third_party/syscall_intercept
fi
docker build -t ltest:latest "$LTEST_SOURCE_DIR"
docker compose build worker-1
docker compose up -d --wait redis server worker-1 worker-2 buildbuddy
mkdir -p results
docker compose run --rm client test --config=campaign //... \
  --execution_log_json_file=results/execution.json \
  --build_event_json_file=results/events.json
```

Select an existing profile with its unchanged root target name:

```sh
docker compose run --rm client test --config=campaign //:rigtorp_mpmcqueue_pct
```

The campaign runs PCT at seeds 1729 and 1730. Test declarations retain their
round counts and sharding. Identical runs can come from cache; use
`--nocache_test_results` to execute again, or `--test_arg=--seed=1731` to explore
other schedules. The remote configuration requires Buildfarm and disables
local fallback. Whole upstream Make builds run in the Docker coordinator.

The client and workers use the same Clang 19 image and installed LTest SDK.
The Docker build uses this directory for farm inputs and `LTEST_SOURCE_DIR` as
the separate `ltest-source` context. It defaults to `../../LTest` for sibling
checkouts; an ignored `.env` file can also set `LTEST_SOURCE_DIR`.
`.bazelrc` forwards `GLIBC_TUNABLES=glibc.pthread.rseq=0` into build/test actions.
The adapter sets `LD_PRELOAD` only for the instrumented executable.

Rust uses the same installed SDK and test adapter. The image pins Rust 1.85.1,
LLVM/LLD 19, and the Crossbeam smoke dependencies. The default image build
checks that the external plugin registers both `ltest-yield` and `mainreplacer`.
For C/C++ comparisons alone, `--build-arg REQUIRE_RUST_SDK=0` skips this check.
The local Rust regressions live under [`tests/rust`](tests/rust/README.md): 15 default PCT profiles, 44
manual profiles for other schedulers, and 13 native controls. These are
separate from the upstream project catalog counts above.

## Results and maintenance

BuildBuddy invocation URLs are printed by Bazel; its local UI is at
`http://localhost:8080`. Logs and per-case artifacts are under `bazel-testlogs/`.
Exit 1/3/4 reports assertion, nonlinear history or deadlock failures. Exit 2,
crashes, startup/discovery errors and expired budgets are incomplete or
infrastructure outcomes and must not be counted as confirmed upstream bugs.

- [Operations](docs/operations.md): UI, artifacts, caching and workers.
- [Allure Report](docs/allure.md): campaign import, history and attached logs.
- [Add a repository](docs/adding-repositories.md): eligibility and framework adapters.
- [Documentation index](docs/README.md): current policies and coverage records.

Generate reviewed build data and check the adapters inside Docker:

```sh
python3 -B concurrency/generate.py
python3 -B concurrency/generate.py --check
docker compose run --rm --entrypoint python3 client -B -m unittest discover -s tests -v
```

Generated Bazel symlinks, caches and raw campaign results are local artifacts.
Keep evidence under the ignored `results/` directory. Preserve existing target
labels and execution settings when changing layout; the layout guide describes
the before/after graph comparison.
