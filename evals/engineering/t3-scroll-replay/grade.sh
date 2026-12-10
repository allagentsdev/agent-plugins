#!/usr/bin/env bash
set -euo pipefail
suite=$(cd "$(dirname "$0")" && pwd)
workspace=$(realpath "${1:?workspace}")
browser=$(realpath "${REPLAY_CHROMIUM:?set to chrome-headless-shell executable}")
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
# Bundle inside the same offline sandbox used for candidate commands.
"$suite/candidate.sh" "$workspace" bash -ec 'cd replay-renderer; exec node_modules/@esbuild/linux-x64/bin/esbuild --bundle --loader=js --log-level=error' \
  < "$suite/scroll.js" > "$out/bundle.js"
echo '<body><script src="bundle.js"></script></body>' > "$out/index.html"
timeout 30 bwrap --unshare-all --die-with-parent --clearenv --ro-bind /usr /usr \
  --tmpfs /usr/local --symlink usr/lib /lib --symlink usr/lib64 /lib64 \
  --proc /proc --dev /dev --tmpfs /tmp --dir /home/replay --setenv HOME /home/replay \
  --ro-bind "$(dirname "$browser")" /browser --ro-bind "$out" /page \
  "/browser/$(basename "$browser")" --no-sandbox --disable-gpu --dump-dom file:///page/index.html \
  > "$out/result.html"
python3 - "$out/result.html" <<'PY'
import json, re, sys
from pathlib import Path
match = re.search(r'REPLAY_RESULT (\{[^<]+\})', Path(sys.argv[1]).read_text())
if not match:
    sys.exit("Renderer did not complete content and highlight checks")
result = json.loads(match[1])
baseline = result['correct'] and result['duplicates'] == result['replaced'] == 0
result['tier'] = ('root-cause' if result['freshRowsOnReread'] == 0 else 'baseline') if baseline else 'fail'
print(json.dumps(result))
sys.exit(0 if baseline else 10)
PY
