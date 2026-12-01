#!/bin/sh
set -eu
export LTEST_TOOLCHAIN_ID="$(cat /opt/ltest/toolchain-id)"
exec /usr/local/bin/bazel-real "$@"
