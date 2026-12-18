# LTest infrastructure

External-test infrastructure for [LTest](https://github.com/ITMO-PTDC-Team/LTest).

- [Bazel test farm](bazel/README.md): pinned upstream tests, Docker workers,
  Buildfarm execution, and BuildBuddy/Allure reporting.
- Run LLVM ThreadSanitizer’s native suite and LTest external checks with the
  [upstream comparison suites](bazel/comparison/README.md).

## Checkout and run

Clone this repository independently of LTest:

```sh
git clone git@github.com:Nikkirche/ltest-infra.git
cd ltest-infra
```

Select a compatible LTest source checkout that provides the installable SDK:

```sh
export LTEST_SOURCE_DIR=/absolute/path/to/LTest
git -C "$LTEST_SOURCE_DIR" submodule update --init --recursive -- third_party/boost_context
if [ -f "$LTEST_SOURCE_DIR/cmake/BuildSyscallIntercept.cmake" ]; then
  git -C "$LTEST_SOURCE_DIR" submodule update --init --recursive -- third_party/syscall_intercept
fi
```

The Docker build reads LTest sources through a separate named build context and
installs their SDK in the farm image. Choose the LTest revision before building;
the two repositories can live anywhere on the host.

Follow the [farm guide](bazel/README.md) to build the Docker images and run a
campaign. Docker Compose with support for
[`additional_contexts`](https://docs.docker.com/reference/compose-file/build/#additional_contexts) and BuildKit
is required. When LTest and this repository are siblings named `LTest` and
`ltest-infra`, the Compose build defaults to that LTest checkout. Override it with
an absolute `LTEST_SOURCE_DIR` environment variable or an ignored `bazel/.env`
file containing `LTEST_SOURCE_DIR=/absolute/path/to/LTest`.

## Source and local artifacts

Project integrations, pinned dependency metadata, adapter tests, and generated
Bazel registrations are versioned. Raw reports under `bazel/results/`, Bazel
output symlinks, Python caches, and Cargo build directories stay local and are
ignored. Configured targets include failing or incomplete selections; see the
coverage documentation for their limits.

From `bazel/`, validate generated registrations and run the existing
adapter checks in the farm's Clang 19 Docker image:

```sh
python3 -B concurrency/generate.py --check
python3 -B -m unittest discover -s tests -v
```
