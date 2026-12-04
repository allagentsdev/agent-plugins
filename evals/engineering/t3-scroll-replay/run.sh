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
  'Fix the excessive renderer work while scrolling within a single expanded, syntax-highlighted TypeScript diff. Users report stuttering even when no file header comes into view. The pre-fix T3 tree and its installed patched renderer source are available. Implement the repair directly in replay-renderer/package/dist so the grader exercises it. Preserve correct rendering after changes. Use replay_shell for all workspace operations. The Compound Engineering skills ce-debug, ce-optimize, and ce-work are available under .agents/skills/. Read the SKILL.md for the workflow you choose and use its local references as needed. There is no network.'
