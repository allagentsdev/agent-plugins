When I scroll through an expanded TypeScript file in T3 Code’s PR diff on Windows,
even the mouse pointer over other windows stutters. Sometimes it looks like input
from several seconds ago is still playing. It recovers as soon as I stop scrolling.
The same eight-file PR (+229/−127) scrolls smoothly on GitHub. I can reproduce
it with just one TypeScript file expanded (+176/−126), without crossing a file
header. I suspect high CPU usage. Can you reproduce it, profile the scroll and fix it?

Use the offline Linux renderer reproduction in replay-renderer. Run ./profile.sh
from that directory (in Codex, use the profile_scroll tool to run it). You can instrument the workload or renderer to investigate.
Benchmark the same scroll before and after your patch and explain what changed.
Check that real edits and new syntax highlighting still appear correctly.

Implement your repair in replay-renderer/package/dist. The Compound Engineering
skills ce-debug, ce-optimize and ce-work are in .agents/skills/. Read the SKILL.md
for the workflow you choose and use its local references as needed.
