"""Run the editable public reproduction through the offline browser sandbox."""
import json
import subprocess
import sys
import tempfile
from pathlib import Path

workspace = Path(sys.argv[1])
expected = Path(sys.argv[2]).read_text().strip()

for line in sys.stdin:
    request = json.loads(line)
    if "id" not in request:
        continue
    response = {"jsonrpc": "2.0", "id": request["id"]}
    method = request["method"]
    if method == "initialize":
        response["result"] = {
            "protocolVersion": request["params"]["protocolVersion"],
            "capabilities": {"tools": {}},
            "serverInfo": {"name": "offline-chromium", "version": "1"},
        }
    elif method == "tools/list":
        response["result"] = {"tools": [{
            "name": "profile_scroll",
            "description": "Run the current replay-renderer/profile.sh in offline Chromium.",
            "inputSchema": {"type": "object", "properties": {}, "additionalProperties": False},
        }]}
    elif method == "tools/call" and request["params"]["name"] == "profile_scroll":
        try:
            identity = workspace.stat()
            if workspace.resolve() != workspace or f"{identity.st_dev}:{identity.st_ino}" != expected:
                raise RuntimeError("Workspace identity changed")
            with tempfile.TemporaryFile() as log:
                run = subprocess.run([Path(__file__).with_name("candidate.sh"), workspace,
                                      "bash", "replay-renderer/profile.sh"], stdout=log,
                                     stderr=subprocess.STDOUT, timeout=60)
                log.seek(max(0, log.tell() - 24000))
                output = log.read().decode(errors="replace")
            failed = bool(run.returncode)
        except subprocess.TimeoutExpired:
            output, failed = "Profile timed out", True
        response["result"] = {"isError": failed, "content": [{"type": "text", "text": output}]}
    elif method == "ping":
        response["result"] = {}
    else:
        response["error"] = {"code": -32601, "message": "Unsupported method"}
    print(json.dumps(response), flush=True)
