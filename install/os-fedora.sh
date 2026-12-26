print_step "Installing fedora base packages..."

require_dnf() {
    if ! command -v dnf >/dev/null 2>&1; then
        print_warn "dnf is not available. This script is intended for Fedora."
        exit 1
    fi
}

dnf_available() {
    local pkg="$1"
    dnf repoquery --available --quiet --qf '%{name}\n' "$pkg" 2>/dev/null | grep -Fxq "$pkg"
}

install_mise() {
    if command -v mise >/dev/null 2>&1; then
        print_step "mise (already installed)"
        return
    fi

    print_step "Installing mise..."
    if ! dnf copr --help >/dev/null 2>&1; then
        sudo dnf install -y 'dnf-command(copr)' || true
    fi

    if sudo dnf copr enable -y jdxcode/mise && sudo dnf install -y mise; then
        print_step "mise installed via COPR (jdxcode/mise)"
        return
    fi

    print_warn "Failed to install mise via COPR; falling back to official installer..."
    curl -fsSL https://mise.run | sh
    export PATH="$HOME/.local/bin:$PATH"
    print_step "mise installed to $HOME/.local/bin"
}

install_starship() {
    if command -v starship >/dev/null 2>&1; then
        print_step "starship (already installed)"
        return
    fi

    if dnf_available starship; then
        print_step "Installing starship via dnf..."
        sudo dnf install -y starship
        return
    fi

    print_step "Installing starship via official installer..."
    mkdir -p "$HOME/.local/bin"
    curl -fsSL https://starship.rs/install.sh | sh -s -- -y -b "$HOME/.local/bin"
    print_step "starship installed to $HOME/.local/bin"
}

install_sheldon() {
    if command -v sheldon >/dev/null 2>&1; then
        print_step "sheldon (already installed)"
        return
    fi

    if dnf_available sheldon; then
        print_step "Installing sheldon via dnf..."
        sudo dnf install -y sheldon
        return
    fi

    print_step "Installing sheldon via official prebuilt binary..."
    mkdir -p "$HOME/.local/bin"
    curl --proto '=https' -fLsS https://rossmacarthur.github.io/install/crate.sh \
        | bash -s -- --repo rossmacarthur/sheldon --to "$HOME/.local/bin"
    print_step "sheldon installed to $HOME/.local/bin"
}

require_dnf

to_install=()
for pkg in "${packages[@]}"; do
    case "$pkg" in mise|starship|sheldon) continue ;; esac
    if rpm -q --whatprovides "$pkg" >/dev/null 2>&1; then
        print_step "$pkg (already installed)"
    else
        to_install+=("$pkg")
    fi
done

if (( ${#to_install[@]} > 0 )); then
    print_step "Installing base packages via dnf: ${to_install[*]}"
    sudo dnf install -y "${to_install[@]}"
fi

mkdir -p "$HOME/.local/bin"

if selected mise; then install_mise; fi
if selected starship; then install_starship; fi
if selected sheldon; then install_sheldon; fi
