#!/usr/bin/env bash
set -euo pipefail
suite=$(cd "$(dirname "$0")" && pwd)
out=$1
w=$2
base=$(cat "$out/base")
"$suite/candidate.sh" "$w" bash -ec \
  'git reset -q "$1" -- replay-renderer/package/dist && git add -A -- replay-renderer/package/dist && git diff --cached --binary --no-ext-diff --no-textconv "$1" -- replay-renderer/package/dist' \
  bash "$base" > "$out/repair.patch"
if test -s "$out/repair.patch"; then
  "$suite/candidate.sh" "$out/grading" git apply --whitespace=nowarn - < "$out/repair.patch"
fi
"$suite/grade.sh" "$out/grading" | tee "$out/result.json"
