#!/usr/bin/env bash
# dxd-ci: plugin-packaging.yml verify git
# Only for signed main pushes in the offline DXD device container.
set -euo pipefail
python3 scripts/verify.py --base "$BASE_SHA"
