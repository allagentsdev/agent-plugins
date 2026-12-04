#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
node_modules/@esbuild/linux-x64/bin/esbuild repro.js --bundle --log-level=error --outfile="$out/main.js"
echo '<body><script src="main.js"></script></body>' > "$out/index.html"
/browser/chrome-headless-shell --no-sandbox --disable-gpu --dump-dom "file://$out/index.html"
