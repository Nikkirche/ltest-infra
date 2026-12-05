#!/usr/bin/env bash
set -euo pipefail

mode=$1
out=$2
adapter=$(dirname "$3")
source=$(dirname "$4")
paired=$5
shift 5

options=()
case "$mode" in
    plain) ;;
    fault) options+=(-DTWIST_FAULTY=ON -DTWIST_FAULT_PLACEMENT=BOTH) ;;
    sim) options+=(-DTWIST_SIM=ON -DTWIST_FAULTY=ON -DTWIST_SIM_ISOLATION=ON -DSURE_EXCEPTIONS=OFF) ;;
esac
while [[ ${1:-} == -D* ]]; do
    options+=("$1")
    shift
done

tests=()
for target in "$@"; do
    if [[ $target == twist_tests_* ]]; then
        tests+=("$target")
    fi
done

build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT

cmake -G Ninja -S "$adapter" -B "$build" \
    -DCMAKE_C_COMPILER=clang-19 -DCMAKE_CXX_COMPILER=clang++-19 \
    -DCMAKE_CXX_FLAGS=-stdlib=libc++ \
    -DCMAKE_BUILD_TYPE=Release '-DCMAKE_CXX_FLAGS_RELEASE=-O2 -UNDEBUG' \
    -DCMAKE_RUNTIME_OUTPUT_DIRECTORY="$build/bin" \
    -DFETCHCONTENT_FULLY_DISCONNECTED=ON -DTWIST_TESTS=ON \
    -DTWIST_ED_STD_ATOMIC_WAIT=ON \
    -DTWIST_SOURCE="$(realpath "$source")" -DPAIRED_FIXTURES="$paired" \
    "-DUPSTREAM_TESTS=$(IFS=';'; printf '%s' "${tests[*]}")" \
    "${options[@]}"
cmake --build "$build" --parallel 4 --target "$@"

# Check that the Bazel registrations cover the upstream CTest inventory.
ctest --test-dir "$build" --show-only=json-v1 |
    python3 -c 'import json, sys
tests = json.load(sys.stdin)["tests"]
expected = set(sys.argv[1:])
actual = {test["name"] for test in tests}
if expected != actual:
    sys.exit(f"CTest inventory differs: missing {sorted(actual - expected)}, extra {sorted(expected - actual)}")
for test in tests:
    if len(test.get("command", [])) != 1:
        sys.exit("Unexpected CTest command for " + test["name"])' "${tests[@]}"

mkdir -p "$out"
for binary in "$@"; do
    cp "$build/bin/$binary" "$out/"
done
