#!/usr/bin/env bash
set -euo pipefail

source_dir=$(dirname "$1")
target=$2
output=$3
shift 3

options=()
if [[ $target == unit_tests ]]; then
    googletest=$(realpath "$(dirname "$1")")
    rapidcheck=$(realpath "$(dirname "$2")")
    options+=(
        -DBUILD_LLI=OFF -DBUILD_TESTS=ON -DGENMC_DEBUG=ON
        -DFETCHCONTENT_FULLY_DISCONNECTED=ON
        "-DFETCHCONTENT_SOURCE_DIR_GOOGLETEST=$googletest"
        "-DFETCHCONTENT_SOURCE_DIR_RAPIDCHECK=$rapidcheck"
    )
fi

build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT
cmake -G Ninja -S "$source_dir" -B "$build" \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_C_COMPILER=clang-19 -DCMAKE_CXX_COMPILER=clang++-19 \
    -DCMAKE_PREFIX_PATH=/usr/lib/llvm-19 \
    "-DCMAKE_CXX_FLAGS=-nostdinc++ -isystem /opt/genmc-gcc/include -isystem /opt/genmc-gcc/include/x86_64-linux-gnu" \
    "-DCMAKE_EXE_LINKER_FLAGS=-L/opt/genmc-gcc/lib -Wl,-rpath,/opt/genmc-gcc/lib" \
    "${options[@]}"
cmake --build "$build" --parallel 4 --target "$target"
cp "$build/bin/$target" "$output"

if [[ $target == genmc ]]; then
    # The driver looks up the LLVM version in config.h.
    cp "$build/include/genmc/lli_config.h" "$1"
fi
