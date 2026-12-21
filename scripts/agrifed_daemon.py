import json
import os
import socket
import sys

os.environ.setdefault("TF_CPP_MIN_LOG_LEVEL", "3")
os.environ.setdefault("TF_ENABLE_ONEDNN_OPTS", "0")

SOCK_PATH = "/tmp/agrifed.sock"

def main():
    from backend.app.inference_engine import AgriFedEngine
    engine = AgriFedEngine()

    if os.path.exists(SOCK_PATH):
        os.unlink(SOCK_PATH)

    af_unix = getattr(socket, "AF_UNIX", None)
    if af_unix is None:
        raise RuntimeError("AF_UNIX socket support is required; run inside WSL.")
    srv = socket.socket(af_unix, socket.SOCK_STREAM)
    srv.bind(SOCK_PATH)
    os.chmod(SOCK_PATH, 0o666)
    srv.listen(8)

    while True:
        conn, _ = srv.accept()
        with conn:
            data = b""
            while not data.endswith(b"\n"):
                chunk = conn.recv(65536)
                if not chunk:
                    break
                data += chunk
            if not data:
                continue
            try:
                req = json.loads(data.decode("utf-8-sig"))
                mode = req.get("mode", "predict")
                if mode == "metrics":
                    metrics = engine.get_metrics()
                    resp = {"ok": True, "metrics": metrics.get("comparison", metrics)}
                elif mode == "ping":
                    resp = {"ok": True}
                else:
                    pred = engine.predict(req.get("payload", {}))
                    resp = {"ok": True, "pred": pred}
            except Exception as exc:
                resp = {"ok": False, "error": str(exc)}
            conn.sendall((json.dumps(resp) + "\n").encode("utf-8"))

if __name__ == "__main__":
    main()
