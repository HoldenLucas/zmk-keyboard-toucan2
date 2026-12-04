#!/bin/bash
# Build all 3 targets in a container (podman or docker). Output .uf2 files land
# in artifacts/.
set -euo pipefail
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="$HOME/.cache/zmk-workspace"
mkdir -p "$WORKSPACE" "$REPO_DIR/artifacts"

# Runtime resolution: CONTAINER wins, else podman/docker on PATH, else borrow
# podman from nixpkgs (winbox has none installed).
if [ -z "${CONTAINER:-}" ]; then
  CONTAINER="$(command -v podman || command -v docker || true)"
  if [ -z "$CONTAINER" ]; then
    exec nix shell nixpkgs#podman -c env CONTAINER=podman "$0" "$@"
  fi
fi

if [ ! -f "$REPO_DIR/container-build.sh" ]; then
  echo "FATAL: missing $REPO_DIR/container-build.sh"
  exit 1
fi

"$CONTAINER" run --rm \
  -v "$REPO_DIR:/src:ro" \
  -v "$WORKSPACE:/workspace" \
  -v "$REPO_DIR/container-build.sh:/workspace/container-build.sh:ro" \
  -v "$REPO_DIR/artifacts:/output" \
  zmkfirmware/zmk-build-arm:3.5 bash /workspace/container-build.sh