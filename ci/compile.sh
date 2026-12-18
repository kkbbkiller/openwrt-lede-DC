#!/usr/bin/env bash
# Run from the LEDE root. Keep the full compiler output off the Actions console.
set -euo pipefail
target=${1:?missing make target}
log="${RUNNER_TEMP:-/tmp}/lede-compile.log"
echo "Building $target with $(nproc) threads"
make -j"$(nproc)" "$target" V=s >"$log" 2>&1 &
build=$!
while kill -0 "$build" 2>/dev/null; do
    if (( SECONDS >= 120 )); then
        date -u
        tail -n 2 "$log" | cut -c 1-220
        ps -C cc1plus,cc1,rustc,go -o etime,pcpu,rss,comm --sort=-pcpu | head -n 6 || true
        df -h .
        SECONDS=0
    fi
    sleep 5
done
if ! wait "$build"; then
    grep -Ei 'fatal error|error:|failed to build|No space left|Killed|Error [0-9]' "$log" | tail -n 35 | cut -c 1-500 || true
    tail -n 60 "$log" | cut -c 1-500
    exit 1
fi
tail -n 4 "$log" | cut -c 1-220
