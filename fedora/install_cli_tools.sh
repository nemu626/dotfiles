#!/usr/bin/env bash

# Fedora CLI / TUI Tools Installation Script (dnf + binary fallbacks + mise)

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="$HOME/.local/bin:$PATH"

INSTALL_EXTRAS=false

usage() {
    cat <<'EOF'
Usage: ./fedora/install_cli_tools.sh [options]

Options:
  --extras    Also install optional tools defined in mise/config.extras.toml
  -h, --help  Show this help message
EOF
}

while (( $# > 0 )); do
    case "$1" in
        --extras)
            INSTALL_EXTRAS=true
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

print_header() {
    echo "======================================"
    echo " Fedora - CLI / TUI tools"
    echo "======================================"
}

print_step() {
    echo "[✓] $1"
}

print_warn() {
    echo "[!] $1"
}

require_dnf() {
    if ! command -v dnf >/dev/null 2>&1; then
        print_warn "dnf is not available. This script is intended for Fedora."
        exit 1
    fi
}

install_eza_binary() {
    if command -v eza >/dev/null 2>&1; then
        print_step "eza (already installed)"
        return
    fi

    local arch target tmp_dir url
    arch="$(uname -m)"
    case "$arch" in
        x86_64)  target="x86_64-unknown-linux-gnu" ;;
        aarch64) target="aarch64-unknown-linux-gnu" ;;
        *)
            print_warn "Unsupported architecture for eza binary fallback: $arch"
            return 1
            ;;
    esac

    tmp_dir="$(mktemp -d)"
    url="https://github.com/eza-community/eza/releases/latest/download/eza_${target}.tar.gz"

    print_step "Installing eza from GitHub Releases ($target)..."
    mkdir -p "$HOME/.local/bin"
    if curl -fsSL "$url" | tar -xz -C "$tmp_dir" && install -m 0755 "$tmp_dir/eza" "$HOME/.local/bin/eza"; then
        rm -rf "$tmp_dir"
        print_step "eza installed to $HOME/.local/bin/eza"
    else
        rm -rf "$tmp_dir"
        print_warn "Failed to install eza from GitHub Releases"
        return 1
    fi
}

install_zellij_binary() {
    if command -v zellij >/dev/null 2>&1; then
        print_step "zellij (already installed)"
        return
    fi

    local arch target tmp_dir url
    arch="$(uname -m)"
    case "$arch" in
        x86_64)  target="x86_64-unknown-linux-musl" ;;
        aarch64) target="aarch64-unknown-linux-musl" ;;
        *)
            print_warn "Unsupported architecture for zellij binary fallback: $arch"
            return 1
            ;;
    esac

    tmp_dir="$(mktemp -d)"
    url="https://github.com/zellij-org/zellij/releases/latest/download/zellij-${target}.tar.gz"

    print_step "Installing zellij from GitHub Releases ($target)..."
    mkdir -p "$HOME/.local/bin"
    if curl -fsSL "$url" | tar -xz -C "$tmp_dir" && install -m 0755 "$tmp_dir/zellij" "$HOME/.local/bin/zellij"; then
        rm -rf "$tmp_dir"
        print_step "zellij installed to $HOME/.local/bin/zellij"
    else
        rm -rf "$tmp_dir"
        print_warn "Failed to install zellij from GitHub Releases"
        return 1
    fi
}

install_bottom_binary() {
    if command -v btm >/dev/null 2>&1; then
        print_step "bottom / btm (already installed)"
        return
    fi

    local arch target tmp_dir url
    arch="$(uname -m)"
    case "$arch" in
        x86_64)  target="x86_64-unknown-linux-gnu" ;;
        aarch64) target="aarch64-unknown-linux-gnu" ;;
        *)
            print_warn "Unsupported architecture for bottom binary fallback: $arch"
            return 1
            ;;
    esac

    tmp_dir="$(mktemp -d)"
    url="https://github.com/ClementTsang/bottom/releases/latest/download/bottom_${target}.tar.gz"

    print_step "Installing bottom (btm) from GitHub Releases ($target)..."
    mkdir -p "$HOME/.local/bin"
    if curl -fsSL "$url" | tar -xz -C "$tmp_dir" && install -m 0755 "$tmp_dir/btm" "$HOME/.local/bin/btm"; then
        rm -rf "$tmp_dir"
        print_step "btm installed to $HOME/.local/bin/btm"
    else
        rm -rf "$tmp_dir"
        print_warn "Failed to install bottom from GitHub Releases"
        return 1
    fi
}

print_header
require_dnf

# CLI / TUI tools to install from Fedora repositories when available
dnf_candidates=(
    # Rust & modern CLI / TUI tools
    bat
    git-delta
    eza
    fd-find
    bottom
    ripgrep
    sd
    zoxide
    fzf
    skim
    gitui
    lazygit
    zellij
    du-dust
    tealdeer

    # Core CLI / TUI tools
    neovim
    tmux
    htop
    jq
    gh
    unzip
    tree
)

# Check availability in a single repoquery call (works on both dnf4 and dnf5)
query_list=("${dnf_candidates[@]}" 7zip p7zip)
available_pkgs="$(dnf repoquery --available --quiet --qf '%{name}\n' "${query_list[@]}" 2>/dev/null | sort -u || true)"

is_available() {
    grep -Fxq "$1" <<< "$available_pkgs"
}

# Resolve 7-Zip package name (Fedora transitioned from p7zip to 7zip)
if is_available 7zip; then
    dnf_candidates+=(7zip)
elif is_available p7zip; then
    dnf_candidates+=(p7zip)
fi

to_install=()
unavailable=()

for pkg in "${dnf_candidates[@]}"; do
    if rpm -q --whatprovides "$pkg" >/dev/null 2>&1; then
        print_step "$pkg (already installed)"
    elif is_available "$pkg"; then
        to_install+=("$pkg")
    else
        unavailable+=("$pkg")
    fi
done

if (( ${#to_install[@]} > 0 )); then
    print_step "Installing CLI / TUI packages via dnf: ${to_install[*]}"
    sudo dnf install -y "${to_install[@]}"
fi

# Fallbacks for tools that may be absent from Fedora official repos (e.g. eza on Fedora 42+, bottom, zellij)
remaining_unavailable=()
for pkg in "${unavailable[@]}"; do
    case "$pkg" in
        eza)
            install_eza_binary || remaining_unavailable+=("$pkg")
            ;;
        zellij)
            install_zellij_binary || remaining_unavailable+=("$pkg")
            ;;
        bottom)
            install_bottom_binary || remaining_unavailable+=("$pkg")
            ;;
        *)
            remaining_unavailable+=("$pkg")
            ;;
    esac
done

if (( ${#remaining_unavailable[@]} > 0 )); then
    print_warn "Not found in Fedora dnf repos: ${remaining_unavailable[*]}"
    print_warn "Optional mise tools can be installed via './fedora/install_cli_tools.sh --extras' (used under 'mise -E extras' / MISE_ENV=extras, not added to the default shell PATH)."
fi

if ! command -v mise >/dev/null 2>&1; then
    print_warn "mise is required. Run './fedora/install_base.sh' first."
    exit 1
fi

echo ""
print_step "Installing mise-managed CLI tools..."
mise trust "$DOTFILES_DIR/mise/config.toml" >/dev/null 2>&1 || true
mise -C "$DOTFILES_DIR" install

if [[ "$INSTALL_EXTRAS" == true ]]; then
    echo ""
    print_step "Installing optional mise tools (mise/config.extras.toml)..."
    mise trust "$DOTFILES_DIR/mise/config.extras.toml" >/dev/null 2>&1 || true
    mise -C "$DOTFILES_DIR" -E extras install
fi

echo ""
print_step "CLI / TUI tools installation complete."
