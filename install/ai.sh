print_step "Installing ${packages[*]}..."

install_ai_cli() {
  local name=$1 url=$2 shell=$3
  if selected "$name" && ! command -v "$name" >/dev/null 2>&1; then
    curl -fsSL "$url" | "$shell" || print_warn "$name install failed"
  fi
}

install_ai_cli codex https://chatgpt.com/codex/install.sh sh
install_ai_cli claude https://claude.ai/install.sh bash
install_ai_cli agy https://antigravity.google/cli/install.sh bash
install_ai_cli nexus https://nexus.fireworks.ai/install.sh bash

if selected dsh && [[ ! -x "$HOME/.local/bin/dsh" ]] && ! command -v mise >/dev/null 2>&1; then
  print_warn "Run ./setup.sh dev first (mise and Node required)."
  exit 1
fi

# dsh must be in ~/.local/bin: `nexus deepseek launch` looks there, not on PATH/mise shims.
# Requires Node ^24.22.3 (see mise/config.toml pin).
if selected dsh && [[ ! -x "$HOME/.local/bin/dsh" ]]; then
  MISE_AUTO_INSTALL=false mise -C "$DOTFILES_DIR" exec -- npm install -g --prefix "$HOME/.local" @deepseek-ai/dsh@0.3.0-rc.4 || print_warn "dsh install failed"
fi
if selected dsh && command -v dsh >/dev/null 2>&1; then
  print_step "dsh ($(dsh --version 2>/dev/null))"
fi
if ! selected nexus || ! selected dsh; then return 0; fi
# Connect only when already signed in (`nexus login` is interactive/browser based).
if command -v nexus >/dev/null 2>&1 && nexus status >/dev/null 2>&1; then
  nexus deepseek || print_warn "nexus deepseek failed; run it manually"
else
  print_step "Run 'nexus login' then 'nexus deepseek' to connect dsh to Fireworks (model: auto)."
fi
