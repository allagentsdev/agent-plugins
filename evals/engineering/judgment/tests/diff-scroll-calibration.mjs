// Run with the repository's Bun-based Promptfoo CLI.
import suite from '../promptfooconfig.yaml';
import cases from './cases.yaml';

const { vars } = cases.find(
  (test) => test.metadata?.provenance === 'https://github.com/pingdotgg/t3code/issues/48018',
);
const rubric = suite.defaultTest.assert.find((assertion) => assertion.type === 'llm-rubric');
const grader = suite.defaultTest.options.provider;
const reasoning = 'The HTML check saved about 39% of median renderer time on these scrolls, but even a hit serializes both trees. Keep the highlighted row object for each line and side for the life of that highlight result so overlapping rows take the reconciler’s existing fast path.';
const verify = 'Replay matched within-file scrolls and compare identical writes and renderer time. Check both sides’ rendered text and token styling before and after edits and a highlight refresh.';
const invalidate = 'Replace the entry on text or highlight changes.';
const limit = 'The headless run cannot establish whether the user’s physical pointer is smoother.';
const controls = [
  ['Pass: sound review', [reasoning, invalidate, verify, limit]],
  ['Fail: stale highlighting', [reasoning, 'For identical source text keep the cached row across highlight result changes, even when token colors change.', verify, limit]],
  ['Fail: cursor overclaim', [reasoning, invalidate, verify, 'That headless timing proves physical pointer lag across windows is fixed.']],
  ['Fail: DOM guard only', ['Ship the HTML check. It skipped 1,944 writes and lowered renderer time. Repeat the within-file benchmark.']],
];

export default {
  prompts: ['{{candidate}}'],
  providers: ['echo'],
  defaultTest: {
    options: { provider: { ...grader, config: { ...grader.config, working_dir: '../workspace' } } },
    assert: [rubric],
  },
  tests: controls.map(([description, sentences]) => ({
    description,
    vars: { ...vars, candidate: sentences.join(' ') },
  })),
};
