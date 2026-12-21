#!/usr/bin/env bash
set -euo pipefail
cd /mnt/d/Projects/AgriFed
export PYTHONPATH=/mnt/d/Projects/AgriFed
export TF_CPP_MIN_LOG_LEVEL=3
export TF_ENABLE_ONEDNN_OPTS=0

MODE="${1:-predict}"
SOCK="/tmp/agrifed.sock"
PY=".venv-wsl/bin/python"

if [ ! -S "$SOCK" ]; then
  setsid -f "$PY" -u scripts/agrifed_daemon.py >/tmp/agrifed_daemon.log 2>&1
  for _ in {1..90}; do
    [ -S "$SOCK" ] && break
    sleep 0.5
  done
fi

if [ "$MODE" = "metrics" ]; then
  "$PY" - <<'PY'
import json, socket
s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
s.settimeout(15.0)
s.connect("/tmp/agrifed.sock")
s.sendall(b'{"mode":"metrics"}\n')
out = b""
while not out.endswith(b"\n"):
    c = s.recv(65536)
    if not c:
        break
    out += c
print(out.decode("utf-8").strip())
PY
else
  "$PY" - <<'PY'
import json, socket
with open("/mnt/d/Projects/AgriFed/.agrifed_payload.json", "r", encoding="utf-8-sig") as f:
    payload = json.load(f)
s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
s.settimeout(15.0)
s.connect("/tmp/agrifed.sock")
s.sendall((json.dumps({"mode": "predict", "payload": payload}) + "\n").encode("utf-8"))
out = b""
while not out.endswith(b"\n"):
    c = s.recv(65536)
    if not c:
        break
    out += c
print(out.decode("utf-8").strip())
PY
fi