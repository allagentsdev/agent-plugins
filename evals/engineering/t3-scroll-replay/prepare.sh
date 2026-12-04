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
# Match the CE revision used by the judgment and Rakazo suites. Export only the
# three skill directories, including their scripts and references, without Git metadata.
ce_revision=d8f8e03237bded06e77bcb3930b43ef841e7eeda
git -C "$source_repo" fetch --quiet --depth=1 https://github.com/EveryInc/compound-engineering-plugin.git "$ce_revision"
mkdir -p "$workspace/.agents/skills"
git -C "$source_repo" archive "$ce_revision" skills/ce-debug skills/ce-optimize skills/ce-work \
  | tar -x --strip-components=1 -C "$workspace/.agents/skills"
git -C "$workspace" init -q --template=
git -C "$workspace" config gc.auto 0
git -C "$workspace" add --force .
git -C "$workspace" -c user.name=Replay -c user.email=replay@example.invalid \
  -c commit.gpgsign=false commit -qm baseline
