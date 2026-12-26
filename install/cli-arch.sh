echo "Installing system CLI tools..."

for package in "${packages[@]}"; do
    if pacman -Qi "$package" &>/dev/null; then
        echo "✓ $package (already installed)"
    else
        echo "→ Installing $package..."
        sudo pacman -S --noconfirm "$package"
    fi
done
