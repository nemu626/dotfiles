#!/usr/bin/env bash

# Fedora Full CLI / TUI Setup Entrypoint (no Hyprland / GUI packages)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

CLI_ARGS=()
LINK_ARGS=()

usage() {
    cat <<'EOF'
Usage: ./fedora/setup.sh [options]

Runs the full Fedora CLI / TUI setup:
  1. ./fedora/install_base.sh
  2. ./fedora/install_cli_tools.sh
  3. ./fedora/create_link.sh

Options:
  --yes       Accept all selections
  --extras    Also install optional tools from mise/config.extras.toml
  --no-chsh   Skip changing the default login shell to zsh
  -h, --help  Show this help message
EOF
}

while (( $# > 0 )); do
    case "$1" in
        --yes) CLI_ARGS+=(--yes) ;;
        --extras)
            CLI_ARGS+=(--extras)
            ;;
        --no-chsh)
            LINK_ARGS+=(--no-chsh)
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            usage >&2
            exit 1
            ;;
    esac
    shift
done

bash "$SCRIPT_DIR/../install/run.sh" fedora all "${CLI_ARGS[@]}"
"$SCRIPT_DIR/create_link.sh" "${LINK_ARGS[@]}"
