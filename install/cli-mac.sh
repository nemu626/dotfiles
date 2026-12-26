if ! command -v brew >/dev/null 2>&1; then
  print_warn "Homebrew is required. Run mac/install_base.sh first to install Homebrew."
  exit 1
fi

brew update || true

print_step "Installing system packages: ${packages[*]}"

for pkg in "${packages[@]}"; do
  if brew ls --versions "$pkg" >/dev/null 2>&1; then
    print_step "$pkg (already installed)"
    continue
  fi

  if brew info "$pkg" >/dev/null 2>&1; then
    print_step "Installing $pkg..."
    brew install "$pkg" || print_warn "Failed to install $pkg"
  else
    print_warn "$pkg not found in Homebrew; skipping"
  fi
done
