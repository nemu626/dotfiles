# Packages with the same name on all three platforms.
packages=(
    bat git-delta eza bottom ripgrep sd zoxide gitui zellij
    neovim tmux unzip tree
)

# Keep package aliases and platform-specific additions here.
case "$platform" in
    arch)   packages+=(fd skim dust p7zip base-devel) ;;
    fedora) packages+=(fd-find skim du-dust fzf lazygit tealdeer htop jq gh) ;;
    mac)    packages+=(fd sk dust p7zip tealdeer htop curl wget) ;;
esac
if [[ $platform == fedora ]]; then packages+=(7zip); fi
# OS installers already offer Starship. Never offer it twice.
if [[ $os == false && $platform != fedora ]]; then packages+=(starship); fi
