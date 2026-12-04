# Build and check the Toucan2 ZMK firmware. The work lives in build.sh
# (launcher) and container-build.sh (west steps run inside the container).

default: build

# Build left, right, and settings_reset firmware into artifacts/
build:
    #!/usr/bin/env bash
    set -euo pipefail
    # Podman leaves runtime state behind across WSL reboots and then refuses to
    # start: a shm lock ("numerical result out of range") and boot-ID-scoped
    # runtime dirs ("current system boot ID differs from cached boot ID").
    # Images live in the storage root, so wiping this costs nothing but a
    # container start; skip it while a build is running.
    if ! pgrep -x podman >/dev/null; then
      rm -f /dev/shm/libpod_rootless_lock_*
      for runtime in "${XDG_RUNTIME_DIR:-}" "$HOME/.xdg-runtime"; do
        [ -n "$runtime" ] || continue
        rm -rf "$runtime/containers" "$runtime/libpod/tmp"
      done
    fi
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
