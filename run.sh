#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  ./run.sh <pi-config-dir> [pi args...]
  ./run.sh --shell <pi-config-dir>

Examples:
  ./run.sh ~/.pi/agent
  ./run.sh ~/.pi/agent --model sonnet
  ./run.sh --shell ~/.pi/agent
EOF
}

if [[ $# -lt 1 ]]; then
  usage
  exit 1
fi

MODE="pi"
if [[ "${1:-}" == "--shell" ]]; then
  MODE="shell"
  shift
fi

if [[ $# -lt 1 ]]; then
  usage
  exit 1
fi

CONFIG_DIR="$1"
shift

if [[ "$CONFIG_DIR" != /* ]]; then
  CONFIG_DIR="$PWD/$CONFIG_DIR"
fi

mkdir -p \
  "$CONFIG_DIR" \
  "$CONFIG_DIR/extensions" \
  "$CONFIG_DIR/skills" \
  "$CONFIG_DIR/prompts" \
  "$CONFIG_DIR/themes" \
  "$CONFIG_DIR/sessions"

IMAGE_NAME="${PI_DOCKER_IMAGE:-pi-dev}"
WORKDIR="$PWD"

docker_args=(
  --rm
  --user "$(id -u):$(id -g)"
  -v "$WORKDIR:/workspace"
  -v "$CONFIG_DIR:/pi-config/agent"
  -w /workspace
  -e PI_CODING_AGENT_DIR=/pi-config/agent
  -e TERM
  -e LANG
)

if [[ -n "${COLORTERM:-}" ]]; then
  docker_args+=(-e COLORTERM)
fi
if [[ -n "${LC_ALL:-}" ]]; then
  docker_args+=(-e LC_ALL)
fi

pass_envs=(
  ANTHROPIC_API_KEY
  OPENAI_API_KEY
  GOOGLE_API_KEY
  GEMINI_API_KEY
  MISTRAL_API_KEY
  GROQ_API_KEY
  OPENROUTER_API_KEY
  XAI_API_KEY
  AZURE_OPENAI_API_KEY
  AWS_ACCESS_KEY_ID
  AWS_SECRET_ACCESS_KEY
  AWS_SESSION_TOKEN
  AWS_REGION
  AWS_DEFAULT_REGION
  PI_OFFLINE
  PI_SKIP_VERSION_CHECK
  PI_TELEMETRY
  HTTP_PROXY
  HTTPS_PROXY
  NO_PROXY
  http_proxy
  https_proxy
  no_proxy
)

for var_name in "${pass_envs[@]}"; do
  if [[ -v "$var_name" ]]; then
    docker_args+=(-e "$var_name")
  fi
done

if [[ -t 0 && -t 1 ]]; then
  docker_args=(-it "${docker_args[@]}")
fi

if [[ "$MODE" == "shell" ]]; then
  exec docker run "${docker_args[@]}" --entrypoint /bin/bash "$IMAGE_NAME" "$@"
fi

exec docker run "${docker_args[@]}" "$IMAGE_NAME" "$@"
