print_step "Installing mac base packages..."

# Ensure Homebrew is installed
if selected homebrew && ! command -v brew >/dev/null 2>&1; then
    print_warn "Homebrew not found. Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    # Add brew to PATH for this script if installed to /opt/homebrew
    if [[ -d "/opt/homebrew/bin" ]]; then
        export PATH="/opt/homebrew/bin:$PATH"
    fi
fi

print_step "Updating Homebrew..."
command -v brew >/dev/null || { print_warn "Homebrew required"; exit 1; }
brew update || true

print_step "Installing base packages: ${packages[*]}"

for pkg in "${packages[@]}"; do
    [[ "$pkg" == homebrew ]] && continue
    if brew ls --versions "$pkg" >/dev/null 2>&1; then
        print_step "$pkg already installed"
        continue
    fi

    if brew info "$pkg" >/dev/null 2>&1; then
        print_step "Installing $pkg via brew..."
        brew install "$pkg" || print_warn "brew install $pkg failed"
    else
        print_warn "$pkg not found in Homebrew."
        # Try fallback for ghostty via cargo if available
        if [[ "$pkg" == "ghostty" ]]; then
            if command -v cargo >/dev/null 2>&1; then
                print_step "Attempting to install ghostty via cargo..."
                cargo install ghostty || print_warn "cargo install ghostty failed"
            else
                print_warn "cargo not available; cannot install ghostty automatically"
            fi
        fi
    fi
done
