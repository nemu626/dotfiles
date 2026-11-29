#!/usr/bin/env bash

# Fedora CLI / TUI Symlink Creation Script (excludes Hyprland and GUI configs)

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_DIR="$HOME/.config"

CHANGE_SHELL=true

usage() {
    cat <<'EOF'
Usage: ./fedora/create_link.sh [options]

Options:
  --no-chsh   Skip changing the default login shell to zsh
  -h, --help  Show this help message
EOF
}

while (( $# > 0 )); do
    case "$1" in
        --no-chsh)
            CHANGE_SHELL=false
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

print_step() {
    echo "[✓] $1"
}

print_warn() {
    echo "[!] $1"
}

create_link() {
    local src="$1"
    local dest="$2"

    if [[ -L "$dest" ]]; then
        rm "$dest"
    elif [[ -e "$dest" ]]; then
        mv "$dest" "$dest.backup.$(date +%Y%m%d%H%M%S)"
        print_warn "Backed up existing $dest"
    fi

    mkdir -p "$(dirname "$dest")"
    ln -sf "$src" "$dest"
    print_step "Linked $(basename "$src") -> $dest"
}

print_step "Creating Fedora CLI / TUI symlinks..."

# Mise (shared defaults; projects can override versions in their own mise.toml)
create_link "$DOTFILES_DIR/mise/config.toml" "$CONFIG_DIR/mise/config.toml"

# Zsh
create_link "$DOTFILES_DIR/zsh/.zshrc" "$HOME/.zshrc"
create_link "$DOTFILES_DIR/zsh" "$CONFIG_DIR/zsh"

# Sheldon
create_link "$DOTFILES_DIR/sheldon" "$CONFIG_DIR/sheldon"

# Starship
create_link "$DOTFILES_DIR/starship/starship.toml" "$CONFIG_DIR/starship.toml"

# Vim
create_link "$DOTFILES_DIR/vim/.vimrc" "$HOME/.vimrc"

# Neovim (user keymaps for an existing LazyVim installation)
if [[ -f "$CONFIG_DIR/nvim/init.lua" ]]; then
    create_link "$DOTFILES_DIR/nvim/lua/config/keymaps.lua" "$CONFIG_DIR/nvim/lua/config/keymaps.lua"
else
    print_warn "Skipping Neovim keymaps link ($CONFIG_DIR/nvim/init.lua not found; re-run after installing LazyVim)"
fi

# Git
create_link "$DOTFILES_DIR/git/.gitconfig" "$HOME/.gitconfig"

# Lazygit
create_link "$DOTFILES_DIR/lazygit/config.yml" "$CONFIG_DIR/lazygit/config.yml"

# Herdr
create_link "$DOTFILES_DIR/herdr/config.toml" "$CONFIG_DIR/herdr/config.toml"

# Required directories
print_step "Creating required directories..."
mkdir -p "$HOME/.local/bin"
mkdir -p "$HOME/.local/state/zsh"
mkdir -p "$HOME/.cache/zsh"

# Ensure Fedora scripts are executable
chmod +x "$DOTFILES_DIR/fedora/"*.sh 2>/dev/null || true

# Change default login shell to zsh
if [[ "$CHANGE_SHELL" == true ]]; then
    if command -v zsh >/dev/null 2>&1; then
        zsh_path="$(grep -m1 -E '^(/usr)?/bin/zsh$' /etc/shells 2>/dev/null || command -v zsh)"
        current_shell="$(getent passwd "${USER:-$(id -un)}" 2>/dev/null | cut -d: -f7 || echo "${SHELL:-}")"
        if [[ "$(basename "${current_shell:-}")" != "zsh" ]]; then
            if command -v chsh >/dev/null 2>&1; then
                print_step "Changing default shell to $zsh_path..."
                if chsh -s "$zsh_path"; then
                    print_step "Changed default shell to zsh (re-login required)"
                else
                    print_warn "Could not change default shell automatically. Run: chsh -s $zsh_path"
                fi
            else
                print_warn "chsh not found. Install 'util-linux-user' and run: chsh -s $zsh_path"
            fi
        else
            print_step "Default shell is already zsh ($current_shell)"
        fi
    else
        print_warn "zsh is not installed yet. Run './fedora/install_base.sh' first."
    fi
fi

echo ""
print_step "Fedora CLI / TUI symlinks created successfully!"
echo "Next: Log out and log back in (or run 'exec zsh') to start using the new setup."
