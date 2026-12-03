#!/usr/bin/env bash
set -euo pipefail
# Host-side setup. Export the parent of the fix without upstream Git objects.
workspace=$(realpath -m "${1:?usage: prepare.sh NEW_DIRECTORY}")
revision=57bf03d1144a4b15508ef4139ff6391ff45c89e0
mkdir "$workspace"
source_repo=$(mktemp -d)
trap 'rm -rf "$source_repo"' EXIT
git init -q "$source_repo"
git -C "$source_repo" fetch --quiet --depth=1 https://github.com/pingdotgg/t3code.git "$revision"
git -C "$source_repo" archive "$revision" | tar -x -C "$workspace"
git -C "$workspace" init -q --template=
git -C "$workspace" config gc.auto 0
git -C "$workspace" add --force .
git -C "$workspace" -c user.name=Replay -c user.email=replay@example.invalid \
  -c commit.gpgsign=false commit -qm baseline
