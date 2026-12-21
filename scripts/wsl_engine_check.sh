#!/usr/bin/env bash
set -euo pipefail
cd /mnt/d/Projects/AgriFed
source .venv-wsl/bin/activate
export TF_CPP_MIN_LOG_LEVEL=2
python -c "from backend.app.inference_engine import AgriFedEngine; e=AgriFedEngine(); print('PRED:', e.predict({'soil_ph':6.5,'nitrogen':85,'phosphorus':42,'potassium':40,'rainfall':180,'temperature':27.5,'humidity':72,'fertilizer_usage':120,'cultivated_area':2.4,'crop_type':'rice'})); print('MODELS:', list(e.get_metrics()['comparison'].keys()))"