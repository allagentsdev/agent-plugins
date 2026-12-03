import { execFile } from "node:child_process";
import { promisify } from "node:util";

const run = promisify(execFile);
export default function (pi) {
  pi.registerTool({
    name: "replay_shell",
    label: "Offline repair workspace",
    description: "Run a bash command in the isolated workspace.",
    parameters: { type: "object", properties: { command: { type: "string" } }, required: ["command"] },
    async execute(_id, { command }, signal) {
      let text;
      try {
        const result = await run(process.env.REPLAY_LAUNCHER, [
          process.env.REPLAY_WORKSPACE, "/bin/bash", "-c", command,
        ], { signal, timeout: 60000, maxBuffer: 1 << 20 });
        text = result.stdout + result.stderr;
      } catch (error) {
        text = `Exit ${error.code}: ${error.stdout ?? ""}${error.stderr ?? error.message}`;
      }
      return { content: [{ type: "text", text: text.slice(-20000) }], details: {} };
    },
  });
}
