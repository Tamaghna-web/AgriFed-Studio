#!/usr/bin/env bash
set -euo pipefail
cd /mnt/d/Projects/AgriFed

sudo apt-get update
sudo apt-get install -y software-properties-common
sudo add-apt-repository -y ppa:deadsnakes/ppa
sudo apt-get update
sudo apt-get install -y python3.12 python3.12-venv

rm -rf .venv-wsl
python3.12 -m venv .venv-wsl
source .venv-wsl/bin/activate
python -m pip install --upgrade pip
pip install fastapi uvicorn joblib numpy pandas scikit-learn==1.6.1 tensorflow

python -c "import joblib, json, tensorflow as tf; p=joblib.load('ml_models/saved_models/preprocessor.joblib'); m=tf.keras.models.load_model('ml_models/saved_models/global_fl_model.keras'); d=json.load(open('ml_models/saved_models/metrics_summary.json')); print('OK:', type(p).__name__, m.input_shape, list(d['comparison'].keys()))"