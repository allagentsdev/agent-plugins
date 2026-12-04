#!/bin/bash
set -euo pipefail
out=$REPLAY_TRIAL
suite=$(cd "$(dirname "$0")" && pwd)
bin=$REPLAY_CODEX_BIN
if [[ " $* " == *" --version "* ]]; then exec "$bin" --version; fi
args=("$@")
for ((i=0;i<${#args[@]};i++)); do
 if [[ ${args[i]} == --cd ]]; then root=${args[i+1]}; args[i+1]="$root/t3"; fi
done
[[ "$(realpath "$root")/" == "$out/workspaces/"* ]]
workspace="$root/t3"
cp -a "$out/pristine" "$workspace"
"$suite/preflight.sh" "$workspace" >&2
echo "$workspace" > "$out/staged"
stat -Lc "%d:%i" "$workspace" > "$out/identity"
export CODEX_HOME="$out/auth" HOME="$out/home"
# JSON string quoting is also valid for TOML basic strings.
toml_string() { python3 -c 'import json, sys; print(json.dumps(sys.argv[1], ensure_ascii=False))' "$1"; }
cat > "$CODEX_HOME/config.toml" <<CONF
default_permissions="replay"
approval_policy="never"
web_search="disabled"
[permissions.replay.filesystem]
":minimal"="read"
"/usr/bin"="read"
"/usr/lib"="read"
"/usr/share"="read"
$(toml_string "$(dirname "$bin")")="read"
$(toml_string "$workspace")="write"
[permissions.replay.network]
enabled=false
[shell_environment_policy]
inherit="none"
[shell_environment_policy.set]
PATH="/usr/bin:/bin"
[mcp_servers.offline_browser]
enabled_tools=["profile_scroll"]
default_tools_approval_mode="approve"
command="/usr/bin/python3"
args=["-I",$(toml_string "$suite/profile-mcp.py"),$(toml_string "$workspace"),$(toml_string "$out/identity")]
[mcp_servers.offline_browser.env]
REPLAY_CHROMIUM=$(toml_string "$REPLAY_CHROMIUM")
CONF
"$bin" sandbox -P replay -C "$workspace" -- /bin/sh -ec 'test ! -r "$1/auth/auth.json"; test ! -e "$1/grading"; test ! -e "$2/scroll.js"; python3 -c "import socket
try: socket.socket()
except PermissionError: pass
else: raise SystemExit(1)"' sh "$out" "$suite"
for arg in "${args[@]}"; do [[ "$arg" != --sandbox ]] || { echo "unexpected sandbox override" >&2; exit 1; }; done
exec "$bin" "${args[@]}"
