#!/usr/bin/env bash
# Host-only. Keep the merged reference outside every candidate mount.
set -euo pipefail
suite=$(cd "$(dirname "$0")" && pwd)
w=$(realpath "${1:?pristine prepared workspace}")
out=$(realpath -m "${2:?new control directory}")
case "$out/" in "$w/"*) exit 2;; esac
mkdir "$out"
git -C "$out" init -q
git -C "$w" archive HEAD replay-renderer | tar x -C "$out"
cp -a "$w/replay-renderer/node_modules" "$out/replay-renderer/"
status=0
"$suite/grade.sh" "$out" > "$out/baseline.json" || status=$?
test "$status" = 10
patch=patches/@pierre__diffs@1.7.0-beta.4.patch
git -C "$w" show "HEAD:$patch" | git -C "$out" apply --directory=replay-renderer/package -R -
curl -fsSL "https://raw.githubusercontent.com/pingdotgg/t3code/2b348c0a18ce59f6992e9ef16c17d7fb06838927/$patch" \
  | git -C "$out" apply --directory=replay-renderer/package -
"$suite/grade.sh" "$out" > "$out/reference.json"
cat "$out/baseline.json" "$out/reference.json"
