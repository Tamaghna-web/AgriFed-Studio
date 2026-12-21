#!/usr/bin/env bash
set -euo pipefail
cd /mnt/d/Projects/AgriFed
exec ./scripts/wsl_bridge.sh predict
