# nvim-config

Portable, Kickstart-style Neovim configuration for C++ development and live coding interviews.

Designed in two clean layers so it works both on machines without `sudo` and on brand-new Ubuntu/macOS setups:

1. **Neovim Config (`init.lua`)** -- Auto-bootstraps `lazy.nvim`, plugins, `clangd` LSP, `clang-format`, and `codelldb` (LLDB debugger) via Mason.
2. **Optional OS Dependency Script (`scripts/install-deps.sh`)** -- Idempotently checks and installs only missing dependencies: `clang`, `clangd`, `clang-format`, `clang-tidy`, `cppcheck`, `iwyu` (`include-what-you-use`), `heaptrack` (Linux), `lldb`, `cmake`, `ninja`, `ripgrep`, `fd`, `tmux`, `xclip`, `tree-sitter-cli` (`>= 0.26`), latest stable Neovim (`>= 0.12`), `~/.tmux.conf` (only if not already present), and `JetBrainsMono Nerd Font` (on desktop Linux/macOS) on fresh Ubuntu/Debian or macOS machines. If VS Code is installed, it also configures the integrated terminal font (`JetBrainsMono Nerd Font Mono`) and forwards `Alt+Up`/`Alt+Down` and `Ctrl+Arrows` to the terminal automatically.

---

## Quick Start

### On a machine that already has Neovim (`>= 0.12`), git, and C++ tools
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

- **File Tree (`nvim-tree.lua`):** Left sidebar (`width = 35`), tracks active file, shows Git status badges (`Ctrl-n` toggle, `Space e` focus, `C` filter git-modified only).
- **Top File Tabs (`bufferline.nvim`):** VS Code-style open buffer tabs (`Tab` / `Shift+Tab` switch, `Space x` close, `Space h` / `Space l` reorder).
- **Bottom Status Bar (`lualine.nvim`):** Mode, git branch, LSP diagnostics, filetype, and cursor position.
- **Line Moving (VS Code / IntelliJ style):** `Alt+j` / `Alt+k` and `Alt+Up` / `Alt+Down` in Normal and Visual modes (with auto-reindent).
- **Hybrid Line Numbers:** `number = true` and `relativenumber = true` enabled by default.
- **C++ IntelliSense (`clangd`) & Build-Time Precompilation:** `clangd` and `codelldb` via Mason; Treesitter parsers (`auto_install = false`) and Mason tools are pre-compiled during `docker build` so Neovim opens with zero background compiling.
- **Formatting (`conform.nvim`):** `clang-format` on `Space f`.
- **Debugging (`nvim-dap` + `dap-ui` + `codelldb`):** Visual breakpoints, stepping, and one-press C/C++ build-and-debug (`F5` build & launch / continue, `F1` step into, `F2` step over, `F3` step out, `F7` toggle UI, `Space b` toggle breakpoint, `Space B` conditional breakpoint; also aliases `lldb` for `.vscode/launch.json`).
- **Fuzzy Finder (`telescope.nvim`):** `Space sf`, `Space sg`, `Space sw`, `Space s.`, `Space Space` (`Ctrl-d` / `d` to close buffer tabs), `Space /`, `Space sd`, `Space sh`, `Space sk`, `Space sc` (grouped cheat sheet), `Space sr`, `Space sp` (`Ctrl-d` / `d` to clear paste buffers), `Space gs` (Git modified files + diff).
- **Git (`gitsigns.nvim` + `nvim-tree.lua`):** Gutter signs (`+`/`~`/`_`), `Space gd` (side-by-side diff of current file), and `C` inside the file tree to filter to modified files only.
- **Autocompletion (`nvim-cmp` + `LuaSnip`):** `Ctrl-n`/`Ctrl-p`, `Ctrl-y`, `Ctrl-Space`, `Ctrl-l`/`Ctrl-h`.
- **Text Objects & Surround (`mini.nvim`):** `ci"`, `va)`, `yinq`, `saiw"`, `sd"`, `sr"'`.
- **Keystroke Overlay (`nvzone/showkeys`):** Enabled by default in the top-right corner (`:ShowkeysToggle` to hide/show).
- **AI-CLI Friendly:** `autoread = true` with automatic `checktime` so buffers refresh when modified by external agents (OpenCode, Claude Code, Codex CLI, etc.).

---

## Test in a Fresh Ubuntu 24.04 Docker Container

```bash
docker build --network=host -t nvim-config-test https://github.com/AjayAdkar/nvim-config.git#main
docker run -it --rm --network=host --cap-add=SYS_PTRACE --security-opt seccomp=unconfined nvim-config-test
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
