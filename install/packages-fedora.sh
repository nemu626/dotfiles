# Core CLI/TUI prerequisites and build toolchain for mise-managed tools
packages=(
    # Shell & user management
    zsh
    util-linux-user
    glibc-langpack-ja

    # VCS & networking
    git
    git-lfs
    curl
    wget
    ca-certificates

    # Archive & compression
    tar
    gzip
    xz

    # Build essentials (needed by mise runtimes / cargo builds)
    gcc
    gcc-c++
    make
    cmake
    pkgconf-pkg-config
    openssl-devel
    zlib-devel
)
packages+=(mise starship sheldon)
