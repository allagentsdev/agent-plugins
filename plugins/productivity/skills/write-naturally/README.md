# Write naturally

For a user guide, the skill follows one familiar task through the actions and results. It checks whether a reader can follow the example without the author explaining it in chat.

## Practical gotchas

- **Long conversations:** an agent can read the skill early and later drift from it. Before the final version, check which guidance it is applying. If the answer is vague or the prose has drifted, ask it to reread the skill and the relevant reference. A claim that it remembers the skill is weaker evidence than a fresh read.
- **Use your paraphrase:** if you need to ask “so you mean …?”, give the agent your plain-language interpretation, confirm the meaning, then ask it to put that explanation into the text. The next reader should understand it without repeating your clarification.
- **Separate wording from judgment:** clearer prose cannot establish whether a concern is a blocker. Settle the evidence and intended action, then ask for a final version that carries that decision and only the context its recipient needs.

For example: “So you mean a caller can send text where an integer is required, and validation accepts it?” Once confirmed: “Put that caller example directly in the comment, with what happens and the proposed follow-up.”

The [core skill](SKILL.md) applies to general prose. It loads additional guidance for [reviews](references/reviews.md) or [technical designs](references/technical-designs.md) when needed. The [public eval suite](../../../../evals/productivity/write-naturally/promptfooconfig.yaml) uses fictional examples, including nontechnical writing. Additional coverage lives in the [private eval repository](https://github.com/allagentsdev/agent-plugins-evals-private).

The guidance on consistent names and splitting hard-to-follow sentences draws on rules 11 and 28 of the MIT-licensed [pstack unslop skill](https://github.com/backnotprop/pstack/blob/9fa04c93a927f6e2adf50803acd227bfb55d77af/skills/unslop/SKILL.md).
