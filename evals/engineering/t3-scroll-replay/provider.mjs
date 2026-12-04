import { spawn } from 'node:child_process';
import { mkdtemp, readFile } from 'node:fs/promises';
import { join } from 'node:path';
import { tmpdir } from 'node:os';
import { fileURLToPath } from 'node:url';

export default class ReplayProvider {
  id() { return 't3-scroll-repair'; }
  async callApi() {
    const path = join(await mkdtemp(join(process.env.REPLAY_OUTPUT_ROOT || tmpdir(), 't3-repair-')), 'trial');
    const script = fileURLToPath(new URL('./trial.sh', import.meta.url));
    const code = await new Promise((resolve, reject) => {
      const child = spawn(script, [path], { stdio: ['ignore', 'ignore', 'inherit'] });
      child.on('error', reject);
      child.on('close', resolve);
    });
    if (code !== 0 && code !== 10) return { error: `Trial exited ${code}. Inspect ${path}` };
    const result = JSON.parse(await readFile(join(path, 'result.json'), 'utf8'));
    return { output: JSON.stringify(result), metadata: { artifacts: path } };
  }
}
