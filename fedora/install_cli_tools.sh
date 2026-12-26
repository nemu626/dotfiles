#!/usr/bin/env bash
# Compatibility entry point for the original combined installation.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
exec bash "$root/install/run.sh" fedora cli dev ai "$@"
