#!/usr/bin/env bash
set -euo pipefail
workspace=$(realpath "${1:?usage: candidate.sh WORKSPACE COMMAND [ARG ...]}")
shift
test -d "$workspace/.git"
# Only this checkout is writable and persistent. No host HOME, sockets or network.
browser=()
if [[ -n "${REPLAY_CHROMIUM:-}" ]]; then
  browser=(--ro-bind "$(dirname "$(realpath "$REPLAY_CHROMIUM")")" /browser)
fi
exec bwrap --unshare-all --die-with-parent --new-session --clearenv \
  --ro-bind /usr /usr --tmpfs /usr/local --symlink usr/bin /bin \
  --symlink usr/lib /lib --symlink usr/lib64 /lib64 --proc /proc --dev /dev \
  --tmpfs /tmp --dir /home/replay --setenv HOME /home/replay --setenv PATH /usr/bin:/bin \
  "${browser[@]}" --bind "$workspace" /workspace --chdir /workspace -- "$@"
