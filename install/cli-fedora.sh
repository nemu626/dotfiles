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

require_dnf

# Check availability in a single repoquery call (works on both dnf4 and dnf5)
query_list=("${packages[@]}")
if selected 7zip; then query_list+=(p7zip); fi
available_pkgs="$(dnf repoquery --available --quiet --qf '%{name}\n' "${query_list[@]}" 2>/dev/null | sort -u || true)"

is_available() {
    grep -Fxq "$1" <<< "$available_pkgs"
}

# Resolve 7-Zip package name (Fedora transitioned from p7zip to 7zip)
to_install=()
unavailable=()

for pkg in "${packages[@]}"; do
    if [[ $pkg == 7zip ]] && ! is_available 7zip && is_available p7zip; then pkg=p7zip; fi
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
