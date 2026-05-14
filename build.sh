#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
IMAGE_NAME="${PI_DOCKER_IMAGE:-pi-dev}"

if ! git -C "$SCRIPT_DIR" pull --ff-only; then
  echo "Warning: git pull failed in $SCRIPT_DIR. Continuing with local sources."
fi

exec docker build -t "$IMAGE_NAME" "$SCRIPT_DIR"
