print_step "Installing arch base packages..."

official=()
aur_packages=()
for pkg in "${packages[@]}"; do
    case "$pkg" in
        paru) ;;
        hyprpolkitagent-git|ttf-hackline-nerd) aur_packages+=("$pkg") ;;
        *) official+=("$pkg") ;;
    esac
done
if (( ${#official[@]} )); then
    sudo pacman -S --needed --noconfirm "${official[@]}"
fi

if selected paru && ! command -v paru >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm base-devel git
    temp_dir=$(mktemp -d)
    git clone https://aur.archlinux.org/paru.git "$temp_dir/paru"
    cd "$temp_dir/paru"
    makepkg -si --noconfirm
    cd -
    rm -rf "$temp_dir"
    print_step "paru installed successfully"
fi

if (( ${#aur_packages[@]} )); then
    paru -S --needed --noconfirm "${aur_packages[@]}"
fi
