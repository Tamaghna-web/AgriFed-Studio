#!/usr/bin/env bash
set -euo pipefail
cd /mnt/d/Projects/AgriFed
source .venv-wsl/bin/activate
export PYTHONPATH=/mnt/d/Projects/AgriFed
export TF_CPP_MIN_LOG_LEVEL=2
pip show streamlit >/dev/null 2>&1 || pip install streamlit
streamlit run ui_app.py --server.headless true