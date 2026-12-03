# T3 diff scroll repair replay

The candidate starts from the tree immediately before the upstream repair. On a Linux
host with Git, Python 3 and Bubblewrap, prepare a new directory outside this repo:

```sh
suite=evals/engineering/t3-scroll-replay
work=$(mktemp -d)
"$suite/prepare.sh" "$work/workspace"
"$suite/preflight.sh" "$work/workspace"
"$suite/candidate.sh" "$work/workspace" git log --oneline --all
```

Preparation requires network access. Candidate commands run in a fresh network and
mount namespace with only the exported checkout, system tools and temporary storage.
Run on a clean Linux image with distribution tools under /usr. Keep model inference
on the host and route every candidate tool call through the launcher. Give the agent
only the symptom and reproduction steps. The judgment suite contains answer material.

This directory currently provides workspace preparation and isolation checks. A model
driver, offline application dependencies and an independently calibrated Chromium
grader are still needed before this replay can produce a repair score.
