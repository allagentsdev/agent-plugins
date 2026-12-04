#!/usr/bin/env bash
set -euo pipefail
suite=$(cd "$(dirname "$0")" && pwd)
out=$(realpath -m "${1:?new output directory}")
mkdir "$out"
w="$out/candidate"
g="$out/grading"
"$suite/prepare.sh" "$w" >&2
"$suite/renderer.sh" "$w" >&2
# Keep a clean grader toolchain outside the candidate namespace.
mkdir "$g"
git -C "$g" init -q
cp -a "$w/replay-renderer" "$g/"
git -C "$w" rev-parse HEAD > "$out/base"
timeout 30m "$suite/run.sh" "$w" > "$out/agent.log" 2>&1
"$suite/score-patch.sh" "$out" "$w"
