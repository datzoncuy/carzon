#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
python3 cloud/verify.py
if ! command -v xvfb-run >/dev/null || ! command -v xauth >/dev/null; then
  if [[ "$(id -u)" != 0 ]]; then echo "Provision xvfb, xauth and Mesa in the Linux image first."; exit 2; fi
  apt-get update -qq
  DEBIAN_FRONTEND=noninteractive apt-get install -y -qq xvfb xauth libgl1-mesa-dri libgl1 libxcursor1 libxinerama1 libxrandr2 libxi6 libasound2t64
fi
if [[ "${1:-}" == --test-only ]]; then shift; fi
python3 cloud/bootstrap.py "$@"
