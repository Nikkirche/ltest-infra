#!/usr/bin/env bash
set -euo pipefail

suite=$1
shift
if [[ $suite == unit ]]; then
    exec "$PWD/$1" --gtest_output="xml:$XML_OUTPUT_FILE"
fi

export GenMC="$PWD/$1"
driver="$PWD/$2"
export CFLAGS="-I$(dirname "$PWD/$3")"
export TERM=dumb LC_ALL=C
shift 3

# The upstream driver's relative include flags are relative to its source root.
cd "$(dirname "$driver")/.."
empty="$TEST_TMPDIR/empty"
mkdir -p "$empty"

case "$suite" in
    main)
        if [[ ${1:-} == --full ]]; then
            shift
            exec bash "$driver" --debug "$@"
        fi
        exec bash "$driver" --debug --fast "$@"
        ;;
    lapor)
        CORRECT_DIRS="$PWD/tests/correct/lapor" WRONG_DIRS="$empty" MODELS="rc11 imm" \
            exec bash "$driver" --debug
        ;;
    weard)
        exec bash scripts/weard-driver.sh
        ;;
    relinche_spec)
        # The specification driver generates temporary files beside its inputs.
        scratch=$(mktemp -d "$TEST_TMPDIR/relinche.XXXXXX")
        cp -RL scripts tests "$scratch/"
        chmod -R u+w "$scratch/tests"
        cd "$scratch"
        log="$TEST_TMPDIR/relinche-spec.log"
        bash scripts/run-relinche-spec.sh 2>&1 | tee "$log"
        # The driver returns the status of its final specification check.
        if grep -Eq 'ERROR[[:space:]]*\|' "$log"; then
            exit 1
        fi
        ;;
    relinche_impl)
        exec bash scripts/run-relinche-impl.sh
        ;;
    cooking)
        # The driver selects variants with an expected modification-order recipe.
        status=0
        for dir in tests/cooking tests/cooking/helper tests/cooking/fs; do
            CORRECT_DIRS="$PWD/$dir" WRONG_DIRS="$empty" MODELS="rc11 imm" \
                bash "$driver" --debug || status=1
        done
        exit "$status"
        ;;
    wrong_fs|wrong_saver)
        CORRECT_DIRS="$empty" WRONG_DIRS="$PWD/tests/wrong/${suite#wrong_}" MODELS=rc11 \
            exec bash "$driver" --debug
        ;;
    *)
        echo "Unknown GenMC suite '$suite'" >&2
        exit 2
        ;;
esac
