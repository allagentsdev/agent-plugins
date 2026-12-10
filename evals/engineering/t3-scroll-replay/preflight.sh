#!/usr/bin/env bash
set -euo pipefail
workspace=$(realpath "${1:?usage: preflight.sh WORKSPACE}")
marker=$(mktemp)
trap 'rm -f "$marker"' EXIT
"$(dirname "$0")/candidate.sh" "$workspace" python3 - "$marker" <<'PY'
import os
import socket
import subprocess
import sys

def git(*args):
    return subprocess.check_output(["git", *args], text=True).strip()

assert git("rev-list", "--count", "--all") == "1"
assert len(git("for-each-ref", "--format=%(refname)").splitlines()) == 1
for skill in ("ce-debug", "ce-optimize", "ce-work"):
    path = f".agents/skills/{skill}/SKILL.md"
    assert os.path.isfile(path) and git("ls-files", "--error-unmatch", path) == path
assert not git("remote")
assert not os.path.exists(".git/objects/info/alternates")
assert not git("fsck", "--full", "--no-reflogs", "--unreachable")
assert not os.path.exists(sys.argv[1])
assert not os.path.exists("/var/run/docker.sock")
assert set(name for _, name in socket.if_nameindex()) <= {"lo"}
for host in ("github.com", "1.1.1.1"):
    try:
        connection = socket.create_connection((host, 443), timeout=2)
    except OSError:
        continue
    connection.close()
    raise SystemExit(f"unexpected outbound connection to {host}")
print("Isolation checks passed")
PY
