#!/usr/bin/env bash
# Builds every example in release, except those in DEBUG_EXAMPLES (separated by spaces).
# It continues when one fails, and lists those that failed at the end.

set -uo pipefail

failed=()
for script in Examples/*/build.sh; do
    directory="$(dirname "$script")"
    example="$(basename "$directory")"
    configuration=release
    if [[ " ${DEBUG_EXAMPLES:-} " == *" $example "* ]]; then
        configuration=debug
    fi
    echo "Building $example in $configuration"
    SECONDS=0
    # build.sh resolves the package relative to the working directory.
    (cd "$directory" && ./build.sh "$configuration") || failed+=("$example")
    echo "Finished $example in ${SECONDS}s"
done

if ((${#failed[@]})); then
    echo "Failed to build: ${failed[*]}" >&2
    exit 1
fi
