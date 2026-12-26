#!/usr/bin/env bash
set -euo pipefail

# Optional OS-level dependency installer for fresh Ubuntu/Debian or macOS machines.
# Safe to run as root (e.g. inside Docker) or as a normal user (uses sudo).

if [ "$(id -u)" -eq 0 ]; then
  SUDO=""
else
  SUDO="sudo"
fi

need_nvim_install() {
  if ! command -v nvim >/dev/null 2>&1; then
    return 0
  fi
  local ver minor
  ver="$(nvim --version | head -n1 | sed -E 's/^NVIM v([0-9]+\.[0-9]+).*/\1/')"
  minor="$(echo "$ver" | cut -d. -f2)"
  local major
  major="$(echo "$ver" | cut -d. -f1)"
  if [ "$major" -eq 0 ] && [ "$minor" -lt 10 ]; then
    return 0
  fi
  return 1
}

install_nvim_linux() {
  local arch pkg tmpdir
  arch="$(uname -m)"
  case "$arch" in
    x86_64)  pkg="nvim-linux-x86_64.tar.gz" ;;
    aarch64|arm64) pkg="nvim-linux-arm64.tar.gz" ;;
    *)
      echo "Unsupported architecture for Neovim release tarball: $arch" >&2
      exit 1
      ;;
  esac

  echo "Installing latest stable Neovim ($pkg) to /usr/local ..."
  tmpdir="$(mktemp -d)"
  curl -fsSL "https://github.com/neovim/neovim/releases/latest/download/${pkg}" -o "${tmpdir}/${pkg}"
  $SUDO tar -C /usr/local --strip-components=1 -xzf "${tmpdir}/${pkg}"
  rm -rf "$tmpdir"
}

install_nerd_font() {
  if [ "$OS" = "Linux" ]; then
    # Skip unused desktop font download when running as root (e.g. headless Docker builds)
    if [ "$(id -u)" -eq 0 ]; then
      return 0
    fi
    if command -v fc-list >/dev/null 2>&1 && fc-list | grep -qi "JetBrainsMono Nerd Font"; then
      echo "JetBrainsMono Nerd Font already installed."
      return 0
    fi
    local font_dir tmpzip
    font_dir="${HOME}/.local/share/fonts/JetBrainsMono"
    tmpzip="$(mktemp --suffix=.zip)"
    echo "Installing JetBrainsMono Nerd Font to ${font_dir} ..."
    mkdir -p "$font_dir"
    curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip" -o "$tmpzip"
    unzip -oq "$tmpzip" -d "$font_dir"
    rm -f "$tmpzip"
    if command -v fc-cache >/dev/null 2>&1; then
      fc-cache -f
    fi
    echo "Font installed! Select 'JetBrainsMono Nerd Font Mono' in your terminal preferences."
  elif [ "$OS" = "Darwin" ]; then
    brew install --cask font-jetbrains-mono-nerd-font || true
  fi
}

OS="$(uname -s)"
case "$OS" in
  Linux)
    if command -v apt-get >/dev/null 2>&1; then
      $SUDO apt-get -o Acquire::http::Pipeline-Depth=0 -o Acquire::BrokenProxy=true update
      $SUDO apt-get -o Acquire::http::Pipeline-Depth=0 install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        clang \
        clang-format \
        clangd \
        cmake \
        curl \
        fd-find \
        git \
        lldb \
        python3 \
        ripgrep \
        tar \
        tmux \
        unzip \
        xclip
      if need_nvim_install; then
        install_nvim_linux
      else
        echo "Neovim >= 0.10 already installed: $(nvim --version | head -n1)"
      fi
      install_nerd_font
    else
      echo "Unsupported Linux distro (apt-get not found). Install: neovim (>=0.10), clang, clangd, clang-format, lldb, cmake, git, ripgrep, fd, tmux, unzip, curl." >&2
      exit 1
    fi
    ;;
  Darwin)
    if ! command -v brew >/dev/null 2>&1; then
      echo "Homebrew not found. Install Homebrew first: https://brew.sh" >&2
      exit 1
    fi
    brew install neovim llvm cmake ripgrep fd tmux
    install_nerd_font
    ;;
  *)
    echo "Unsupported OS: $OS" >&2
    exit 1
    ;;
esac

echo ""
echo "=== Installed versions ==="
nvim --version | head -n1
clang++ --version | head -n1
clangd --version | head -n1
lldb --version | head -n1
rg --version | head -n1
echo "Done. Next step:"
echo "  git clone https://github.com/AjayAdkar/nvim-config.git ~/.config/nvim && nvim"
