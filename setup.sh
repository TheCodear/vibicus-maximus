#!/usr/bin/env bash
set -euo pipefail

START_MARKER="# >>> PI SETUP >>>"
END_MARKER="# <<< PI SETUP <<<"

usage() {
  cat <<'EOF'
Usage:
  ./setup.sh <user-shell-rc>

Examples:
  ./setup.sh ~/.profile
EOF
}

expand_path() {
  case "$1" in
    "~") printf '%s\n' "$HOME" ;;
    "~/"*) printf '%s/%s\n' "$HOME" "${1#~/}" ;;
    *) printf '%s\n' "$1" ;;
  esac
}

config() {
  local build_dir="$1"

  cat <<EOF
$START_MARKER
export PI_CONFIG_DIR="\$HOME/.pi/agent"
export PI_BUILD_DIR="$build_dir"
export PI_TELEMETRY=false
export PI_DOCKER_IMAGE="vipi:latest"

alias vipi="\$PI_BUILD_DIR/run.sh \$PI_CONFIG_DIR"
alias vipi_rebuild="\$PI_BUILD_DIR/build.sh"
$END_MARKER
EOF
}

has_pi_config() {
  local file="$1"

  awk -v start_marker="$START_MARKER" -v end_marker="$END_MARKER" '
    $0 == start_marker { in_block = 1 }
    in_block && $0 == end_marker { found = 1; exit }
    END { exit(found ? 0 : 1) }
  ' "$file"
}

replace_pi_config() {
  local file="$1"
  local replacement="$2"
  local tmp_file

  tmp_file="$(mktemp)"
  awk -v start_marker="$START_MARKER" -v end_marker="$END_MARKER" -v replacement="$replacement" '
    $0 == start_marker && !replaced {
      print replacement
      in_block = 1
      replaced = 1
      next
    }
    in_block {
      if ($0 == end_marker) {
        in_block = 0
      }
      next
    }
    { print }
  ' "$file" > "$tmp_file"

  mv "$tmp_file" "$file"
}

append_pi_config() {
  local file="$1"
  local replacement="$2"

  if [[ -s "$file" ]]; then
    if [[ -n "$(tail -c 1 "$file" 2>/dev/null || true)" ]]; then
      printf '\n' >> "$file"
    fi
    printf '\n' >> "$file"
  fi

  printf '%s\n' "$replacement" >> "$file"
}

if [[ $# -ne 1 ]]; then
  usage
  exit 1
fi

target_file="$(expand_path "$1")"
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
config_block="$(config "$script_dir")"

mkdir -p -- "$(dirname -- "$target_file")"

created_file=false
if [[ ! -e "$target_file" ]]; then
  touch "$target_file"
  created_file=true
fi

if has_pi_config "$target_file"; then
  replace_pi_config "$target_file" "$config_block"
  action="replaced"
else
  append_pi_config "$target_file" "$config_block"
  action="appended"
fi

if [[ "$created_file" == true ]]; then
  echo "Warning: created $target_file because it did not exist."
  echo "Make sure your shell sources this file from the appropriate rc file."
fi

if [[ "$action" == "replaced" ]]; then
  echo "Replaced existing PI configuration in $target_file"
else
  echo "Appended PI configuration to $target_file"
fi
