#!/usr/bin/env bash
set -euo pipefail

PI_AGENT_DIR="${PI_CODING_AGENT_DIR:-/pi-config/agent}"
DEFAULT_AGENT_DIR="/opt/pi-defaults/agent"

mkdir -p \
  "$PI_AGENT_DIR" \
  "$PI_AGENT_DIR/extensions" \
  "$PI_AGENT_DIR/skills" \
  "$PI_AGENT_DIR/prompts" \
  "$PI_AGENT_DIR/themes" \
  "$PI_AGENT_DIR/sessions"

if [[ -f "$DEFAULT_AGENT_DIR/settings.json" && ! -e "$PI_AGENT_DIR/settings.json" ]]; then
  cp "$DEFAULT_AGENT_DIR/settings.json" "$PI_AGENT_DIR/settings.json"
fi

if [[ $# -gt 0 ]]; then
  case "$1" in
    bash|/bin/bash|sh|/bin/sh)
      exec "$@"
      ;;
    pi)
      shift
      ;;
  esac
fi

exec pi "$@"
