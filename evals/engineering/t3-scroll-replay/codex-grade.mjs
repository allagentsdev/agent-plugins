import { spawnSync } from 'node:child_process';
import { readFileSync, statSync, realpathSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';

export default function grade() {
  const out = process.env.REPLAY_TRIAL;
  const workspace = readFileSync(join(out, 'staged'), 'utf8').trim();
  const id = statSync(workspace, { bigint: true });
  if (realpathSync(workspace) !== workspace ||
      String(id.dev) + ':' + String(id.ino) !== readFileSync(join(out, 'identity'), 'utf8').trim()) {
    throw Error('Candidate workspace identity changed');
  }
  const run = spawnSync(fileURLToPath(new URL('./score-patch.sh', import.meta.url)),
    [out, workspace], { encoding: 'utf8' });
  if (![0, 10].includes(run.status)) throw Error(run.stderr || String(run.error));
  const { tier } = JSON.parse(run.stdout);
  return { pass: tier !== 'fail', score: { fail: 0, baseline: 0.5, 'root-cause': 1 }[tier], reason: tier };
}
