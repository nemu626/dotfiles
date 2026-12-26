if ! command -v mise >/dev/null 2>&1; then
    if [[ $platform == arch ]] && command -v paru >/dev/null 2>&1; then
        paru -S --noconfirm mise
    elif [[ $platform == arch ]] && command -v yay >/dev/null 2>&1; then
        yay -S --noconfirm mise
    else
        print_warn "mise is required. Run ./setup.sh os first or install mise manually."
        exit 1
    fi
fi

config=config.toml
args=(-C "$DOTFILES_DIR")
if [[ $group == extras ]]; then
    config=config.extras.toml
    args+=(-E extras)
fi
if [[ $platform == fedora ]]; then
    mise trust "$DOTFILES_DIR/mise/$config" >/dev/null 2>&1 || true
fi
print_step "Installing selected mise tools..."
mise "${args[@]}" install "${packages[@]}"
