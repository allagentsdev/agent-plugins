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
base=$(git -C "$w" rev-parse HEAD)
timeout 30m "$suite/run.sh" "$w" > "$out/agent.log" 2>&1
"$suite/candidate.sh" "$w" bash -ec \
  'git reset -q "$1" -- replay-renderer/package/dist && git add -A -- replay-renderer/package/dist && git diff --cached --binary --no-ext-diff --no-textconv "$1" -- replay-renderer/package/dist' \
  bash "$base" > "$out/repair.patch"
if test -s "$out/repair.patch"; then
  "$suite/candidate.sh" "$g" git apply --whitespace=nowarn - < "$out/repair.patch"
fi
"$suite/grade.sh" "$g" | tee "$out/result.json"
