# nvim-config

Portable, Kickstart-style Neovim configuration for C++ development and live coding interviews.

Designed in two clean layers so it works both on machines without `sudo` and on brand-new Ubuntu/macOS setups:

1. **Neovim Config (`init.lua`)** -- Auto-bootstraps `lazy.nvim`, plugins, `clangd` LSP, `clang-format`, and `codelldb` (LLDB debugger) via Mason.
2. **Optional OS Dependency Script (`scripts/install-deps.sh`)** -- Installs `clang`, `clangd`, `clang-format`, `lldb`, `cmake`, `ripgrep`, `fd`, `tmux`, `xclip`, latest stable Neovim (`>= 0.10`), and `JetBrainsMono Nerd Font` (on desktop Linux/macOS) on fresh Ubuntu/Debian or macOS machines. After running it, select **`JetBrainsMono Nerd Font Mono`** in your terminal preferences so file/folder/git icons render properly.

---

## Quick Start

### On a machine that already has Neovim (`>= 0.10`), git, and C++ tools
```bash
git clone https://github.com/AjayAdkar/nvim-config.git ~/.config/nvim && nvim
```

### Zero-footprint mode (do not overwrite an existing Neovim config)
```bash
git clone https://github.com/AjayAdkar/nvim-config.git ~/.config/nvim-ajay
NVIM_APPNAME=nvim-ajay nvim
```

### On a fresh Ubuntu/Debian or macOS machine
```bash
git clone https://github.com/AjayAdkar/nvim-config.git ~/.config/nvim
~/.config/nvim/scripts/install-deps.sh
nvim
```

---

## What Is Included

- **File Tree (`nvim-tree.lua`):** Left sidebar (`width = 35`), tracks active file (`Ctrl-n` toggle, `Space e` focus).
- **Hybrid Line Numbers:** `number = true` and `relativenumber = true` enabled by default.
- **C++ IntelliSense (`clangd`):** Auto-installed via Mason with `gd`, `gD`, `gr`, `gI`, `K`, `Space rn`, `Space ca`, `Space ds`, `Space ws`.
- **Formatting (`conform.nvim`):** `clang-format` on `Space f`.
- **Debugging (`nvim-dap` + `dap-ui` + `codelldb`):** Visual breakpoints and stepping (`F5` continue, `F1` step into, `F2` step over, `F3` step out, `F7` toggle UI, `Space b` toggle breakpoint, `Space B` conditional breakpoint).
- **Fuzzy Finder (`telescope.nvim`):** `Space sf`, `Space sg`, `Space sw`, `Space s.`, `Space Space`, `Space /`, `Space sd`, `Space sh`, `Space sk`, `Space sr`.
- **Autocompletion (`nvim-cmp` + `LuaSnip`):** `Ctrl-n`/`Ctrl-p`, `Ctrl-y`, `Ctrl-Space`, `Ctrl-l`/`Ctrl-h`.
- **Text Objects & Surround (`mini.nvim`):** `ci"`, `va)`, `yinq`, `saiw"`, `sd"`, `sr"'`.
- **AI-CLI Friendly:** `autoread = true` with automatic `checktime` so buffers refresh when modified by external agents (OpenCode, Claude Code, Codex CLI, etc.).

---

## Test in a Fresh Ubuntu 24.04 Docker Container

```bash
docker build -t nvim-config-test .
docker run -it --rm nvim-config-test
# Inside container:
nvim main.cpp
```

---

## Default C++ Flags (`.clangd`)

Copy `.clangd` into any single-file C++ directory for default `-std=c++17 -Wall -Wextra` diagnostics in `clangd`:

```yaml
CompileFlags:
  Add: [-std=c++17, -Wall, -Wextra]
```

For multi-file CMake projects, generate `compile_commands.json` instead:

```bash
cmake -DCMAKE_EXPORT_COMPILE_COMMANDS=ON -B build
ln -s build/compile_commands.json .
```
