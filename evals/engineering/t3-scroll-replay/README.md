# T3 diff scroll repair replay

Can an agent eliminate redundant DOM writes while scrolling and preserve changed text
and syntax highlighting? The candidate edits the pre-fix renderer distribution inside
the T3 source snapshot. The host transfers its diff to a clean renderer for grading.

## Run

Use a Linux x86-64 runner with Git, npm, OpenSSL, curl, Bash, Python 3, Bubblewrap with
user namespaces, Bun dependencies, a Chrome for Testing headless shell, and an
authenticated Pi CLI (tested with 1.7.0). Run from the agent-plugins root:

```sh
suite=evals/engineering/t3-scroll-replay
export REPLAY_CHROMIUM=/absolute/path/to/chrome-headless-shell
export REPLAY_OUTPUT_ROOT=$(mktemp -d)
export REPLAY_MODEL=github-copilot/gpt-6.2-sol
bun run --bun promptfoo eval -c "$suite/promptfooconfig.yaml" \
  --max-concurrency 1 --no-cache --no-share -o "$REPLAY_OUTPUT_ROOT/score.json"
```

For Codex, use the same Linux prerequisites and `REPLAY_CHROMIUM`. With an
authenticated Codex home, run the SDK through oh-my-promptfoo:

```sh
"$suite/run-codex.sh" "$REPLAY_OUTPUT_ROOT/codex"
```

Supply a new output directory per invocation. This runs the repository-pinned
Linux Codex CLI on GPT-6.2-Sol with high reasoning effort. Its native shell
can edit the checkout. The `profile_scroll` tool executes the editable public
profile script inside Bubblewrap, where Chromium can use local process sockets.
The reference, grading copy and credentials stay outside the candidate workspace.
Both harnesses apply their patches to clean renderer copies for scoring.

Each trial retains the model log, candidate workspace, patch, grader workspace and
result JSON. The host fetches dependencies before the run and handles inference.
Preparation stages ce-debug, ce-optimize and ce-work from Compound Engineering v3.38.1 under
.agents/skills/, including their references and scripts. The task asks Pi to choose a
workflow and read its SKILL.md through the sandbox. The JSON tool trace records the
reads. The score depends on renderer behavior. Pi receives one sandboxed shell tool. The candidate checkout has one new commit and
no remotes. Use a clean Linux runner with only distribution tools under /usr.
Keep reference patches, provenance, previous trials and grader code outside the
candidate mount.

## Calibrate

```sh
work=$(mktemp -d)
"$suite/prepare.sh" "$work/pristine"
"$suite/renderer.sh" "$work/pristine"
"$suite/calibrate.sh" "$work/pristine" "$work/controls"
```

Chromium runs the worker highlight codec, diff layout and column reconciler from the
patched package. The fixture supplies synthetic highlighted lines and advances two overlapping 24-line viewports by 40
lines. It checks text and highlighting, counts identical writes and replaced
overlapping token nodes, then changes text and highlighting and checks again.
Timing includes the assertions and is diagnostic. The score covers the renderer
path. Whole-app input, pnpm patch packaging and physical cursor responsiveness
are outside this simulation.

The candidate receives the user-reported symptoms and a request to profile and
benchmark a matched scroll. In the offline workspace, run `./profile.sh` from
`replay-renderer/` to exercise the public 40-frame workload in Chromium. It
reports elapsed time and can be instrumented. The grading checks stay on the host.

The pre-fix tree scores 0. A correct repair that preserves overlapping token nodes
and eliminates identical DOM writes earns a passing baseline score of 0.5. It earns
1 if rereading highlighted lines already visited returns stable row objects in
the same highlight result. The calibration checks these tiers against the pre-fix
tree, a reconstruction of the fork's HTML comparison, and the merged upstream fix.
This measure covers reuse during scrolling. It does not measure initial highlighting
cost or memory retained on larger files.
