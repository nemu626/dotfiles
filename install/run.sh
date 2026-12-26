#!/usr/bin/env bash
set -euo pipefail
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
platform=$1
shift

print_step() { echo "[✓] $1"; }
print_warn() { echo "[!] $1" >&2; }
usage() {
    echo "Usage: ./setup.sh {os|cli|dev|ai|aliases|all} ... [--extras] [--yes]"
    echo "  --yes accepts all items without prompting. Default: all groups."
    echo "  os = base packages, cli = system CLI tools, dev = mise tools, ai = Nexus, dsh, Codex, Claude Code and Antigravity"
    echo "  aliases = configure interactive Zsh command replacements only"
    echo "  --extras requires dev or all. Run create_link.sh separately for your OS."
}

os=false cli=false dev=false ai=false extras=false accept=false configure_aliases=false

for arg in "$@"; do
    case "$arg" in
        os) os=true ;;
        cli) cli=true ;;
        dev) dev=true ;;
        ai) ai=true ;;
        aliases) configure_aliases=true ;;
        all) os=true cli=true dev=true ai=true ;;
        --yes) accept=true ;;
        --extras) extras=true ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown argument: $arg" >&2; usage >&2; exit 2 ;;
    esac
done
if ! $os && ! $cli && ! $dev && ! $ai && ! $configure_aliases; then
    os=true cli=true dev=true ai=true
fi
if [[ $extras == true && $dev != true ]]; then usage >&2; exit 2; fi

case "$platform" in
    arch|mac|fedora) ;;
    *) echo "Unsupported OS: $platform" >&2; exit 1 ;;
esac
if [[ $accept == false && ( ! -t 0 || ! -t 1 ) ]]; then
    print_warn "Interactive terminal required. Use --yes to accept all items."
    exit 2
fi

export PATH="$HOME/.local/bin:$PATH"
if [[ $platform == mac ]]; then
    export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
fi

source "$DOTFILES_DIR/install/checklist.sh"

# Read the simple string keys in our [tools] tables without requiring mise yet.
mise_packages() {
    packages=()
    local tool
    while IFS= read -r tool; do
        packages+=("$tool")
    done < <(awk '
        /^\[/ { tools = ($0 == "[tools]"); next }
        tools && /^[[:space:]]*[^#[:space:]].*=/ {
            sub(/=.*/, ""); gsub(/[[:space:]"]/, ""); print
        }
    ' "$DOTFILES_DIR/mise/$1")
    if (( ! ${#packages[@]} )); then print_warn "No tools in $1"; exit 1; fi
}

selected() { [[ " ${packages[*]} " == *" $1 "* ]]; }

# Collect every choice before invoking an installer. Package names contain no spaces.
groups=()
choices=()
choose() {
    if [[ $accept == false ]]; then checklist "$2"; fi
    if (( ${#packages[@]} )); then
        groups+=("$1")
        choices+=("${packages[*]}")
    fi
}

if [[ $accept == false ]]; then
    printf '\033[?1049h'
    trap 'printf "\033[?1049l"' EXIT
fi
if [[ $os == true ]]; then
    source "$DOTFILES_DIR/install/packages-$platform.sh"
    choose os 'OS packages'
fi
if [[ $cli == true ]]; then
    source "$DOTFILES_DIR/install/cli.sh"
    choose cli 'CLI tools'
fi
if [[ $dev == true ]]; then
    mise_packages config.toml
    choose dev 'Development (mise)'
    if [[ $extras == true ]]; then
        mise_packages config.extras.toml
        choose extras 'Optional tools (mise)'
    fi
fi
if [[ $ai == true ]]; then
    packages=(nexus dsh codex claude agy)
    choose ai 'AI tools'
fi
# Keep unattended package installs from overwriting personal preferences.
if $configure_aliases || { $cli && ! $accept; }; then
    prefs="$HOME/.config/dotfiles/zsh-replacements"
    packages=()
    while read -r name target options; do
        if [[ $name == "$target" ]]; then target=$options; fi
        packages+=("$name=$target")
    done < "$DOTFILES_DIR/zsh/replacements.txt"
    if ! $accept; then checklist 'Zsh aliases (interactive only)' "$prefs"; fi
    groups+=(aliases)
    choices+=("${packages[*]-}")
fi
if [[ $accept == false ]]; then
    printf '\033[?1049l'
    trap - EXIT
fi
if (( ! ${#groups[@]} )); then echo "Nothing selected."; exit 0; fi
for i in "${!groups[@]}"; do
    printf '%s: %s\n' "${groups[i]}" "${choices[i]:-(none)}"
done
if [[ $accept == false ]]; then
    IFS= read -r -p 'Apply selections? [Y/n] ' answer || exit 130
    case $answer in ''|y|Y|yes) ;; *) exit 130 ;; esac
fi

for i in "${!groups[@]}"; do
    group=${groups[i]}
    if [[ $group == aliases ]]; then
        mkdir -p "$(dirname "$prefs")"
        read -ra items <<< "${choices[i]}"
        {
            if (( ${#items[@]} )); then
                printf '%s\n' "${items[@]%%=*}"
            fi
        } > "$prefs"
        print_step "Saved $prefs. Start a new Zsh session to apply."
        continue
    fi
    read -ra packages <<< "${choices[i]}"
    case "$group" in
        os|cli) installer="$group-$platform" ;;
        dev|extras) installer=dev ;;
        ai) installer=ai ;;
    esac
    (source "$DOTFILES_DIR/install/$installer.sh")
done
