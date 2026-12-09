#!/usr/bin/env bash
set -euo pipefail

manifest=$PWD/$1
archives=$(dirname -- "$manifest")
root=$(mktemp -d "$TEST_TMPDIR/llvm-tsan.XXXXXX")
reports=$TEST_UNDECLARED_OUTPUTS_DIR
llvm=${LLVM19_PREFIX:-/usr/lib/llvm-19}
lit=$llvm/build/utils/lit/lit.py
jobs=${TSAN_JOBS:-4}
lit_args=()
if [[ ${2:-} == --report-only ]]; then
    lit_args+=(--ignore-fail)
fi
mkdir -p "$reports"

while read -r _ archive; do
    name=${archive%-19.1.7.src.tar.xz}
    mkdir -- "$root/$name"
    tar xf "$archives/$archive" --strip-components=1 -C "$root/$name"
done < "$manifest"

cmake -G Ninja -S "$root/compiler-rt" -B "$root/build" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_C_COMPILER="$llvm/bin/clang" \
    -DCMAKE_CXX_COMPILER="$llvm/bin/clang++" \
    -DCMAKE_C_COMPILER_TARGET=x86_64-linux-gnu \
    -DCMAKE_CXX_COMPILER_TARGET=x86_64-linux-gnu \
    -DLLVM_MAIN_SRC_DIR="$root/llvm" \
    -DLLVM_CMAKE_DIR="$llvm/lib/cmake/llvm" \
    -DLLVM_EXTERNAL_LIT="$lit" \
    -DCOMPILER_RT_TEST_COMPILER="$llvm/bin/clang" \
    -DCOMPILER_RT_TEST_CXX_COMPILER="$llvm/bin/clang++" \
    -DCOMPILER_RT_DEFAULT_TARGET_ONLY=ON \
    -DCOMPILER_RT_INCLUDE_TESTS=ON \
    -DCOMPILER_RT_BUILD_BUILTINS=OFF \
    -DCOMPILER_RT_BUILD_ORC=OFF 2>&1 | tee "$reports/configure.log"
cmake --build "$root/build" --parallel "$jobs" \
    --target tsan TsanUnitTests libcxx_tsan 2>&1 | tee "$reports/build.log"

run_lit() {
    local name=$1
    shift
    python3 "$lit" -v -j "$jobs" --timeout 30 "${lit_args[@]}" \
        -o "$reports/$name.json" "$@" 2>&1 | tee "$reports/$name.log"
}

suites=$root/build/test/tsan
status=0
run_lit native-static "$suites/X86_64Config" "$suites/Unit" || status=1
run_lit native-dynamic "$suites/X86_64LinuxDynamicConfig" \
    --param append_target_cflags=-shared-libsan || status=1
exit "$status"
