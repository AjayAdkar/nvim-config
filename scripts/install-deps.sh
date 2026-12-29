#!/usr/bin/env bash
set -euo pipefail

# Optional OS-level dependency installer for fresh Ubuntu/Debian or macOS machines.
# Safe to run as root (e.g. inside Docker) or as a normal user (uses sudo).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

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
  if [ "$major" -eq 0 ] && [ "$minor" -lt 12 ]; then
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

need_tree_sitter_cli_install() {
  if ! command -v tree-sitter >/dev/null 2>&1; then
    return 0
  fi
  local ver major minor
  ver="$(tree-sitter --version | head -n1 | sed -E 's/^tree-sitter ([0-9]+\.[0-9]+).*/\1/')"
  major="$(echo "$ver" | cut -d. -f1)"
  minor="$(echo "$ver" | cut -d. -f2)"
  if [ "$major" -eq 0 ] && [ "$minor" -lt 26 ]; then
    return 0
  fi
  return 1
}

install_tree_sitter_cli_linux() {
  if ! need_tree_sitter_cli_install; then
    echo "tree-sitter-cli >= 0.26 already installed: $(tree-sitter --version | head -n1)"
    return 0
  fi

  local arch asset tmpdir
  arch="$(uname -m)"
  case "$arch" in
    x86_64)  asset="tree-sitter-linux-x64.gz" ;;
    aarch64|arm64) asset="tree-sitter-linux-arm64.gz" ;;
    *)
      echo "Unsupported architecture for tree-sitter-cli release binary: $arch" >&2
      exit 1
      ;;
  esac

  echo "Installing latest tree-sitter-cli ($asset) to /usr/local/bin/tree-sitter ..."
  tmpdir="$(mktemp -d)"
  curl -fsSL "https://github.com/tree-sitter/tree-sitter/releases/latest/download/${asset}" -o "${tmpdir}/${asset}"
  gunzip -c "${tmpdir}/${asset}" > "${tmpdir}/tree-sitter"
  $SUDO install -m 0755 "${tmpdir}/tree-sitter" /usr/local/bin/tree-sitter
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
    if brew list --cask font-jetbrains-mono-nerd-font >/dev/null 2>&1; then
      echo "JetBrainsMono Nerd Font already installed."
    else
      brew install --cask font-jetbrains-mono-nerd-font || true
    fi
  fi
}

install_tmux_conf() {
  # Skip user config copy when running as root (Dockerfile copies .tmux.conf directly)
  if [ "$(id -u)" -eq 0 ]; then
    return 0
  fi
  if [ -f "${HOME}/.tmux.conf" ]; then
    echo "~/.tmux.conf already exists; leaving untouched."
    return 0
  fi
  if [ -f "${REPO_DIR}/.tmux.conf" ]; then
    cp "${REPO_DIR}/.tmux.conf" "${HOME}/.tmux.conf"
    echo "Installed Neovim-friendly ~/.tmux.conf."
  fi
}

configure_vscode() {
  local vscode_dir=""
  if [ "$OS" = "Linux" ]; then
    if [ "$(id -u)" -eq 0 ]; then
      return 0
    fi
    vscode_dir="${HOME}/.config/Code/User"
  elif [ "$OS" = "Darwin" ]; then
    vscode_dir="${HOME}/Library/Application Support/Code/User"
  fi

  if [ -z "$vscode_dir" ] || [ ! -d "$vscode_dir" ] || ! command -v python3 >/dev/null 2>&1; then
    return 0
  fi

  python3 - "$vscode_dir" <<'PY'
import json
import sys
from pathlib import Path

vscode_dir = Path(sys.argv[1])

# 1. settings.json: set Nerd Font for integrated terminal
settings_path = vscode_dir / "settings.json"
settings = {}
if settings_path.exists():
    raw = settings_path.read_text().strip()
    if raw:
        try:
            settings = json.loads(raw)
        except json.JSONDecodeError as exc:
            print(f"Skipping {settings_path} (not strict JSON / may contain comments): {exc}")
            settings = None

if settings is not None and isinstance(settings, dict):
    desired_font = "JetBrainsMono Nerd Font Mono"
    if settings.get("terminal.integrated.fontFamily") != desired_font:
        settings["terminal.integrated.fontFamily"] = desired_font
        settings_path.write_text(json.dumps(settings, indent=4) + "\n")
        print(f"Updated {settings_path} with terminal Nerd Font.")
    else:
        print(f"{settings_path} already has terminal Nerd Font.")

# 2. keybindings.json: forward Alt+Up / Alt+Down to terminal (Neovim line moving)
kb_path = vscode_dir / "keybindings.json"
bindings = []
if kb_path.exists():
    raw = kb_path.read_text().strip()
    if raw:
        try:
            bindings = json.loads(raw)
        except json.JSONDecodeError as exc:
            print(f"Skipping {kb_path} (not strict JSON / may contain comments): {exc}")
            bindings = None

if bindings is not None and isinstance(bindings, list):
    desired = [
        {
            "key": "alt+up",
            "command": "workbench.action.terminal.sendSequence",
            "args": {"text": "\u001b[1;3A"},
            "when": "terminalFocus",
        },
        {
            "key": "alt+down",
            "command": "workbench.action.terminal.sendSequence",
            "args": {"text": "\u001b[1;3B"},
            "when": "terminalFocus",
        },
        {
            "key": "ctrl+up",
            "command": "workbench.action.terminal.sendSequence",
            "args": {"text": "\u001b[1;5A"},
            "when": "terminalFocus",
        },
        {
            "key": "ctrl+down",
            "command": "workbench.action.terminal.sendSequence",
            "args": {"text": "\u001b[1;5B"},
            "when": "terminalFocus",
        },
        {
            "key": "ctrl+right",
            "command": "workbench.action.terminal.sendSequence",
            "args": {"text": "\u001b[1;5C"},
            "when": "terminalFocus",
        },
        {
            "key": "ctrl+left",
            "command": "workbench.action.terminal.sendSequence",
            "args": {"text": "\u001b[1;5D"},
            "when": "terminalFocus",
        },
    ]
    changed = False
    for entry in desired:
        exists = any(
            isinstance(b, dict)
            and b.get("key") == entry["key"]
            and b.get("command") == entry["command"]
            and b.get("when") == entry["when"]
            for b in bindings
        )
        if not exists:
            bindings.append(entry)
            changed = True
    if changed:
        kb_path.write_text(json.dumps(bindings, indent=4) + "\n")
        print(f"Updated {kb_path} with Alt+Up/Down and Ctrl+Arrow terminal forwarding.")
    else:
        print(f"{kb_path} already has Alt+Up/Down and Ctrl+Arrow terminal forwarding.")
PY
}

OS="$(uname -s)"
case "$OS" in
  Linux)
    if command -v apt-get >/dev/null 2>&1; then
      apt_pkgs=(
        build-essential
        ca-certificates
        clang
        clang-format
        clang-tidy
        clangd
        cmake
        cppcheck
        curl
        fd-find
        git
        heaptrack
        iwyu
        lldb
        ninja-build
        python3
        ripgrep
        tar
        tmux
        unzip
        xclip
      )
      missing_pkgs=()
      for pkg in "${apt_pkgs[@]}"; do
        if ! dpkg -s "$pkg" >/dev/null 2>&1; then
          missing_pkgs+=("$pkg")
        fi
      done
      if [ "${#missing_pkgs[@]}" -gt 0 ]; then
        echo "Installing missing APT packages: ${missing_pkgs[*]}"
        $SUDO apt-get -o Acquire::http::Pipeline-Depth=0 -o Acquire::BrokenProxy=true update
        $SUDO apt-get -o Acquire::http::Pipeline-Depth=0 install -y --no-install-recommends "${missing_pkgs[@]}"
      else
        echo "All required APT packages are already installed."
      fi
      if need_nvim_install; then
        install_nvim_linux
      else
        echo "Neovim >= 0.12 already installed: $(nvim --version | head -n1)"
      fi
      install_tree_sitter_cli_linux
      install_nerd_font
      install_tmux_conf
      configure_vscode
    else
      echo "Unsupported Linux distro (apt-get not found). Install: neovim (>=0.12), tree-sitter-cli (>=0.26), clang, clangd, clang-format, clang-tidy, cppcheck, iwyu, heaptrack, lldb, cmake, ninja, git, ripgrep, fd, tmux, unzip, curl." >&2
      exit 1
    fi
    ;;
  Darwin)
    if ! command -v brew >/dev/null 2>&1; then
      echo "Homebrew not found. Install Homebrew first: https://brew.sh" >&2
      exit 1
    fi
    brew_pkgs=(neovim llvm cmake ninja ripgrep fd tmux tree-sitter-cli cppcheck include-what-you-use)
    missing_brew=()
    for pkg in "${brew_pkgs[@]}"; do
      if ! brew list --formula "$pkg" >/dev/null 2>&1; then
        missing_brew+=("$pkg")
      fi
    done
    if [ "${#missing_brew[@]}" -gt 0 ]; then
      echo "Installing missing Homebrew formulae: ${missing_brew[*]}"
      brew install "${missing_brew[@]}"
    else
      echo "All required Homebrew formulae are already installed."
    fi
    install_nerd_font
    install_tmux_conf
    configure_vscode
    ;;
  *)
    echo "Unsupported OS: $OS" >&2
    exit 1
    ;;
esac

echo ""
echo "=== Installed versions ==="
nvim --version | head -n1
tree-sitter --version | head -n1
command -v tmux >/dev/null 2>&1 && tmux -V | head -n1 || true
command -v ninja >/dev/null 2>&1 && echo "ninja $(ninja --version | head -n1)" || true
clang++ --version | head -n1
clangd --version | head -n1
lldb --version | head -n1
rg --version | head -n1
echo "Done. Next step:"
echo "  git clone https://github.com/AjayAdkar/nvim-config.git ~/.config/nvim && nvim"
