#!/usr/bin/env bash
# Stage the exact released renderer with T3's pre-fix patch before going offline.
set -euo pipefail
workspace=$(realpath "${1:?workspace}")
suite=$(cd "$(dirname "$0")" && pwd)
fixture="$workspace/replay-renderer"
mkdir "$fixture"
cd "$fixture"
pkg=$(npm pack @pierre/diffs@1.7.0-beta.4 --silent)
test "$(openssl dgst -sha512 -binary "$pkg" | openssl base64 -A)" = "QtsUN1eO1hfAie0SUBRZ8xfjzybetaOzq3xFPw7UYl/XLkx9KxQ1uRDXHat4B44S2SW8HBt63yWKCSzQ6OQmEQ=="
tar xzf "$pkg"
rm "$pkg"
(cd "$workspace" && git apply --directory=replay-renderer/package "$workspace/patches/@pierre__diffs@1.7.0-beta.4.patch")
cp "$suite/dependencies/"{package.json,package-lock.json} .
cp "$suite/"{repro.js,profile.sh} .
npm ci --workspaces=false --no-audit --no-fund --ignore-scripts
git add -f repro.js profile.sh package package.json package-lock.json
git -c user.name=Replay -c user.email=replay@example.invalid commit -q --amend --no-edit
git reflog expire --expire=now --all
git gc --prune=now --quiet
