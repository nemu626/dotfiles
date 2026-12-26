# aliases.zsh - Shell aliases

# ==========================================
# Modern CLI Replacements
# ==========================================
# Only override standard commands in a human-facing interactive shell.
() {
    local prefs="$HOME/.config/dotfiles/zsh-replacements"
    local name replacement required
    local -a enabled
    if [[ -f $prefs ]]; then
        enabled=("${(@f)$(<"$prefs")}")
    fi
    [[ -o interactive && -t 0 && -z ${ZSH_EXECUTION_STRING-} ]] || return 0
    while read -r name replacement; do
        # Remove stale definitions when reloading after a selection change.
        if [[ ${aliases[$name]-} == "$replacement" ]]; then
            unalias "$name"
        fi
        [[ ${DOTFILES_NO_ALIASES:-0} != 1 ]] || continue
        if [[ -f $prefs ]]; then
            (( ${enabled[(Ie)$name]} )) || continue
        elif [[ $name == cat ]]; then
            # Keep the previous defaults until the first setup.
            continue
        fi
        required=${replacement%% *}
        [[ $name == cd ]] && required=zoxide
        (( $+commands[$required] )) && alias "$name=$replacement"
    done < "$HOME/.config/zsh/replacements.txt"
    return 0
}

alias ll='eza -la --icons --group-directories-first --git'
alias la='eza -a --icons --group-directories-first'
alias lt='eza --tree --icons --level=2'

# ==========================================
# Navigation
# ==========================================
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

alias -g ...='../..'
alias -g ....='../../..'

# ==========================================
# Git
# ==========================================
alias g='git'
alias ga='git add'
alias gc='git commit'
alias gcm='git commit -m'
alias gco='git checkout'
alias gd='git diff | delta'
alias gds='git diff --staged | delta'
alias gl='git log --oneline -20'
alias gp='git pull'
alias gs='git status'
alias gsw='git switch'
alias gsc='git switch -c'
alias gst='git stash'
alias gstp='git stash pop'

alias lg='lazygit'
alias gui='gitui'

# ==========================================
# Editor
# ==========================================
alias v='nvim'

# ==========================================
# System
# ==========================================
alias sctl='systemctl'
alias jctl='journalctl'

# Pacman / AUR
alias pac='sudo pacman'
alias pacs='sudo pacman -S'
alias pacr='sudo pacman -Rns'
alias pacu='sudo pacman -Syu'
alias pacq='pacman -Qs'
alias paci='pacman -Si'
alias pacf='pacman -Fl'

# yay / paru
if command -v paru &>/dev/null; then
    alias yay='paru'
fi

# ==========================================
# Utilities
# ==========================================
alias c='clear'
alias h='history'
alias j='jobs -l'
alias path='echo $PATH | tr ":" "\n"'
alias now='date +"%Y-%m-%d %H:%M:%S"'
alias week='date +%V'

if [[ $OSTYPE == darwin* ]]; then
    alias ports='lsof -nP -iTCP -sTCP:LISTEN -iUDP'
else
    alias ports='ss -tulanp'
fi
alias myip='curl -s ifconfig.me'
alias lgit='lazygit'

# ==========================================
# Hyprland
# ==========================================
alias hc='hyprctl'
alias hr='hyprctl reload'
alias hs='hyprctl clients'
alias hw='hyprctl workspaces'

# ==========================================
# Quick Config Edits
# ==========================================
alias zshconf='$EDITOR ~/.zshrc'
alias hyprconf='$EDITOR ~/.config/hypr/hyprland.conf'
alias wayconf='$EDITOR ~/.config/waybar/config.jsonc'
alias keybindconf='$EDITOR ~/.config/hypr/conf.d/keybinds.conf'
alias aliasconf='$EDITOR ~/.config/zsh/aliases.zsh'
# ==========================================
# Safety
# ==========================================
if [[ $OSTYPE == linux* ]]; then
    alias chown='chown --preserve-root'
    alias chmod='chmod --preserve-root'
    alias chgrp='chgrp --preserve-root'
else
    # Clear the old GNU-only aliases when this file is sourced again on macOS.
    unalias chown chmod chgrp 2>/dev/null || true
fi


# My Personal Commands
alias hb='hibi'
alias ws='cd ~/workspace'

# ntl(node task runner)
alias nt='ntl -A -s 25'

# diffnav
alias gdiff='git diff HEAD | diffnav'
alias sdiff='git diff --staged | diffnav'
alias udiff='git diff | diffnav'
