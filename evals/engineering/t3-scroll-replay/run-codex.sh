#!/usr/bin/env bash
set -euo pipefail
suite=$(cd "$(dirname "$0")" && pwd)
repo=$(git -C "$suite" rev-parse --show-toplevel)
out=$(realpath -m "${1:?supply a new artifact directory}")
mkdir -m 700 "$out"
cd "$repo"
export REPLAY_TRIAL="$out" ALLAGENTS_WORKSPACE_ROOT="$out/workspaces"
export ALLAGENTS_LOCAL_SOURCE_ROOT="$out/pristine/.agents/skills"
export REPLAY_CODEX_LAUNCHER="$suite/codex-launcher.sh"
export REPLAY_CODEX_BIN="$repo/node_modules/@openai/codex-linux-x64/vendor/x86_64-unknown-linux-musl/bin/codex"
export REPLAY_CHROMIUM=$(realpath "${REPLAY_CHROMIUM:?}")
mkdir "$out"/{auth,home,workspaces,grading}
trap 'rm -f "$out/auth/auth.json"' EXIT
ln -s "$(realpath "${CODEX_HOME:-$HOME/.codex}/auth.json")" "$out/auth/auth.json"
"$suite/prepare.sh" "$out/pristine"
"$suite/renderer.sh" "$out/pristine"
git -C "$out/pristine" rev-parse HEAD > "$out/base"
git -C "$out/grading" init -q
cp -a "$out/pristine/replay-renderer" "$out/grading/"
bun run --bun promptfoo eval -c "$suite/codex.yaml" --max-concurrency 1 --no-cache --no-share -o "$out/score.json"
