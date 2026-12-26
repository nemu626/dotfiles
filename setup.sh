#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
case "$(uname -s)" in
    Darwin) platform=mac ;;
    Linux)
        source /etc/os-release
        platform="$ID"
        ;;
    *) echo "Unsupported operating system" >&2; exit 1 ;;
esac
exec bash "$root/install/run.sh" "$platform" "$@"
