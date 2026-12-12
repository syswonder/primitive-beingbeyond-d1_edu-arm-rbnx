#!/usr/bin/env bash
# Build phase: locate the deployment Python env, run rbnx validate + codegen and
# a compile check. Dependency and SDK installation lives in the deployment repo
# robot-beingbeyond-d1_edu (see its README "Environment setup").
set -euo pipefail
PKG_ROOT="${RBNX_PACKAGE_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
PYTHON="${D1_ARM_PYTHON:-$HOME/miniconda3/envs/d1_edu_env/bin/python3}"
if [[ ! -x "$PYTHON" ]]; then
  echo "[d1_arm] Python env not found at $PYTHON" >&2
  echo "  Set D1_ARM_PYTHON=<python> to an env with the deployment repo requirements installed, or create it:" >&2
  echo "    git clone https://github.com/syswonder/robot-beingbeyond-d1_edu" >&2
  echo "    see https://github.com/syswonder/robot-beingbeyond-d1_edu README "Environment setup"" >&2
  exit 1
fi
RBNX="${RBNX_BIN:-$HOME/.cargo/bin/rbnx}"
[[ -x "$RBNX" ]] || { echo "[d1_arm] rbnx binary not found; set RBNX_BIN" >&2; exit 1; }
export PATH="$(dirname "$PYTHON"):$(dirname "$RBNX"):$PATH"
export PYTHONPATH="$($RBNX path robonix-api):$PKG_ROOT:${PYTHONPATH:-}"
cd "$PKG_ROOT"
"$RBNX" validate "$PKG_ROOT"
FLAGS=()
[[ "${RBNX_BUILD_CLEAN:-}" == "1" ]] && FLAGS+=(--clean)
"$RBNX" codegen -p "$PKG_ROOT" --python "$PYTHON" "${FLAGS[@]}"
"$PYTHON" -m compileall -q d1_arm
echo "[d1_arm] build done"
