#!/usr/bin/env bash
set -euo pipefail
cd /mnt/d/Projects/AgriFed
source .venv-wsl/bin/activate
export TF_CPP_MIN_LOG_LEVEL=2
uvicorn backend.app.main:app --reload --host 0.0.0.0 --port 8000