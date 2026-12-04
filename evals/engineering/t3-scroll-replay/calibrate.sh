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
# Recreate the fork's HTML equality guard on the pre-fix renderer.
file="$out/replay-renderer/package/dist/dom/ColumnReconciler.js"
cp "$file" "$out/original.js"
python3 - "$file" <<'PYTHON'
from pathlib import Path
import sys
p = Path(sys.argv[1])
old = "if (previous == null || previous.children !== next.children) element.innerHTML = hastToHtml(next.children);"
assert p.read_text().count(old) == 1
p.write_text(p.read_text().replace(old, """if (previous == null || previous.children !== next.children) {
    const html = hastToHtml(next.children);
    if (element.innerHTML !== html) element.innerHTML = html;
  }"""))
PYTHON
"$suite/grade.sh" "$out" > "$out/fork-equivalent.json"
mv "$out/original.js" "$file"
patch=patches/@pierre__diffs@1.7.0-beta.4.patch
git -C "$w" show "HEAD:$patch" | git -C "$out" apply --directory=replay-renderer/package -R -
curl -fsSL "https://raw.githubusercontent.com/pingdotgg/t3code/2b348c0a18ce59f6992e9ef16c17d7fb06838927/$patch" \
  | git -C "$out" apply --directory=replay-renderer/package -
"$suite/grade.sh" "$out" > "$out/reference.json"
python3 - "$out" <<'PYTHON'
import json, sys
from pathlib import Path
for name, expected in [('baseline', 'fail'), ('fork-equivalent', 'baseline'), ('reference', 'root-cause')]:
    result = json.loads((Path(sys.argv[1]) / (name + '.json')).read_text())
    assert result['tier'] == expected, (name, result)
    print(name, result)
PYTHON
