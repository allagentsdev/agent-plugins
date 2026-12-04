#!/usr/bin/env bash
set -euo pipefail
suite=$(cd "$(dirname "$0")" && pwd)
export REPLAY_WORKSPACE=$(realpath "${1:?workspace}")
export REPLAY_LAUNCHER="$suite/candidate.sh"
"$suite/preflight.sh" "$REPLAY_WORKSPACE"
empty=$(mktemp -d)
trap 'rmdir "$empty"' EXIT
cd "$empty"
pi -p --mode json --no-session --no-context-files --no-skills --no-prompt-templates \
  --no-extensions --no-mcp --tools replay_shell -e "$suite/shell.ts" \
  --model "${REPLAY_MODEL:-github-copilot/gpt-6.2-sol}" \
  "$(cat "$suite/task.md")"
