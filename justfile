# Build and check the Toucan2 ZMK firmware. The work lives in build.sh
# (launcher) and container-build.sh (west steps run inside the container).

default: build

# Build left, right, and settings_reset firmware into artifacts/
build:
    #!/usr/bin/env bash
    set -euo pipefail
    # Podman leaves a shm lock behind when WSL reboots, then fails with
    # "numerical result out of range". Drop it unless a build is running.
    pgrep -x podman >/dev/null || rm -f /dev/shm/libpod_rootless_lock_*
    ./build.sh

# Verify keymap invariants: KEYS_L/KEYS_R halves, no shadowed combos
check:
    nix shell nixpkgs#python3 -c python3 test_positions.py
    nix shell nixpkgs#python3 -c python3 test_combos.py

# List built firmware
artifacts:
    ls -l artifacts/*.uf2

# Drop west sources and build outputs; next build refetches everything
clean:
    rm -rf "$HOME/.cache/zmk-workspace" artifacts/*.uf2
