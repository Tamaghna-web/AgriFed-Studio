#!/usr/bin/env bash
set -euo pipefail
cd /mnt/d/Projects/AgriFed

PY_DIR="$HOME/.local/opt/python3.12"
if [ ! -x "$PY_DIR/bin/python3.12" ]; then
  mkdir -p "$HOME/.local/opt" /tmp/py312
  ARCH="$(uname -m)"
  case "$ARCH" in
    x86_64)  ASSET="cpython-3.12.8+20250106-x86_64-unknown-linux-gnu-install_only.tar.gz" ;;
    aarch64) ASSET="cpython-3.12.8+20250106-aarch64-unknown-linux-gnu-install_only.tar.gz" ;;
    *) echo "Unsupported arch: $ARCH"; exit 1 ;;
  esac
  URL="https://github.com/astral-sh/python-build-standalone/releases/download/20250106/${ASSET}"
  curl -fsSL "$URL" -o /tmp/py312/py.tar.gz
  tar -xzf /tmp/py312/py.tar.gz -C /tmp/py312
  rm -rf "$PY_DIR"
  mv /tmp/py312/python "$PY_DIR"
  rm -rf /tmp/py312
fi

rm -rf .venv-wsl
"$PY_DIR/bin/python3.12" -m venv .venv-wsl
source .venv-wsl/bin/activate
python -m pip install --upgrade pip
pip install fastapi uvicorn joblib numpy pandas scikit-learn==1.6.1 tensorflow

python -c "import joblib, json, tensorflow as tf; p=joblib.load('ml_models/saved_models/preprocessor.joblib'); m=tf.keras.models.load_model('ml_models/saved_models/global_fl_model.keras'); d=json.load(open('ml_models/saved_models/metrics_summary.json')); print('OK:', type(p).__name__, m.input_shape, list(d['comparison'].keys()))"