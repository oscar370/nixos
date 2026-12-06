#!/usr/bin/env bash

set -euo pipefail

FLAKE_DIR="$(cd "$(dirname "$0")" && pwd)"
HARDWARE_CONFIG="$FLAKE_DIR/host/hardware-configuration.nix"

echo "Generating hardware configuration..."

# Write to a temporary file first so a failure doesn't leave an empty config
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

sudo nixos-generate-config --show-hardware-config >"$tmp"
install -m 644 "$tmp" "$HARDWARE_CONFIG"

echo "Written to $HARDWARE_CONFIG"
echo "Now configure your files, then run: sudo nixos-rebuild boot --flake $FLAKE_DIR"
