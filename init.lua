-- Portable Kickstart-style Neovim config for C++ development & interviews
-- Repository: https://github.com/AjayAdkar/nvim-config
-- Zero-footprint test:
--   git clone https://github.com/AjayAdkar/nvim-config.git ~/.config/nvim-ajay
--   NVIM_APPNAME=nvim-ajay nvim

-- Leader must be set before plugins are loaded
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Disable netrw so nvim-tree cleanly owns directory browsing
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

--------------------------------------------------------------------------------
-- Core Options
--------------------------------------------------------------------------------
local opt = vim.opt

-- Hybrid line numbers (absolute on current line, relative above/below)
opt.number = true
opt.relativenumber = true

-- Editing & UI comfort
opt.cursorline = true
opt.signcolumn = "yes"
opt.termguicolors = true
opt.scrolloff = 8
opt.wrap = false
opt.mouse = "a"
opt.undofile = true
opt.updatetime = 250
opt.timeoutlen = 500

-- Search behavior
opt.ignorecase = true
opt.smartcase = true

-- Split behavior
opt.splitright = true
opt.splitbelow = true

-- Indentation defaults (overridden per project by .clang-format / .editorconfig)
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.smartindent = true

-- Sync yank/put with system clipboard when a clipboard tool (xclip/wl-copy) is available
vim.schedule(function()
  opt.clipboard = "unnamedplus"
end)

-- Auto-reload buffers when modified externally (e.g. by AI CLI agents)
opt.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI" }, {
  desc = "Auto-reload files changed outside Neovim",
  group = vim.api.nvim_create_augroup("auto-reload", { clear = true }),
  callback = function()
    if vim.fn.getcmdwintype() == "" then
      vim.cmd("checktime")
    end
  end,
})

-- Brief highlight when yanking text
vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight when yanking text",
  group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
  callback = function()
    vim.highlight.on_yank()
  end,
})

--------------------------------------------------------------------------------
-- Core Keymaps (aligned with Kickstart.nvim cheat sheet)
--------------------------------------------------------------------------------
local map = vim.keymap.set

map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- Split navigation
map("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to left split" })
map("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to right split" })
map("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to lower split" })
map("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to upper split" })
map("n", "<C-Left>", "<C-w><C-h>", { desc = "Move focus to left split" })
map("n", "<C-Right>", "<C-w><C-l>", { desc = "Move focus to right split" })
map("n", "<C-Down>", "<C-w><C-j>", { desc = "Move focus to lower split" })
map("n", "<C-Up>", "<C-w><C-k>", { desc = "Move focus to upper split" })

-- Move lines / selections up and down (VS Code / IntelliJ style)
map("n", "<A-j>", "<cmd>m .+1<CR>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>m .-2<CR>==", { desc = "Move line up" })
map("n", "<A-Down>", "<cmd>m .+1<CR>==", { desc = "Move line down" })
map("n", "<A-Up>", "<cmd>m .-2<CR>==", { desc = "Move line up" })
map("v", "<A-j>", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "<A-k>", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })
map("v", "<A-Down>", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "<A-Up>", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- Diagnostics
map("n", "[d", function()
  vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "Prev diagnostic message" })
map("n", "]d", function()
  vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Next diagnostic message" })
map("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Open diagnostic quickfix list" })

--------------------------------------------------------------------------------
-- Bootstrap lazy.nvim
--------------------------------------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    lazyrepo,
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    error("Error cloning lazy.nvim:\n" .. out)
  end
end
vim.opt.rtp:prepend(lazypath)

--------------------------------------------------------------------------------
-- Plugins
--------------------------------------------------------------------------------
require("lazy").setup({
  -- Colorscheme
  {
    "folke/tokyonight.nvim",
    priority = 1000,
    config = function()
      require("tokyonight").setup({ style = "night" })
      vim.cmd.colorscheme("tokyonight-night")
    end,
  },

  -- File explorer sidebar (left, width 35, tracks active file)
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("nvim-tree").setup({
        sync_root_with_cwd = true,
        respect_buf_cwd = false,
        update_focused_file = {
          enable = true,
          update_root = false,
        },
        view = {
          side = "left",
          width = 35,
          preserve_window_proportions = true,
        },
        actions = {
          open_file = {
            quit_on_open = false,
            resize_window = true,
          },
        },
        renderer = {
          highlight_opened_files = "all",
          highlight_git = "name",
        },
        git = { enable = true },
      })

      map("n", "<C-n>", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle file explorer" })
      map("n", "<leader>e", "<cmd>NvimTreeFocus<CR>", { desc = "Focus file explorer" })
    end,
  },

  -- Top file tabs bar (VS Code style)
  {
    "akinsho/bufferline.nvim",
    version = "*",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("bufferline").setup({
        options = {
          mode = "buffers",
          separator_style = "thin",
          always_show_bufferline = true,
          show_buffer_close_icons = false,
          show_close_icon = false,
          diagnostics = "nvim_lsp",
          offsets = {
            {
              filetype = "NvimTree",
              text = "File Explorer",
              text_align = "left",
              separator = true,
            },
          },
        },
      })

      map("n", "<Tab>", "<cmd>BufferLineCycleNext<CR>", { desc = "Next buffer tab" })
      map("n", "<S-Tab>", "<cmd>BufferLineCyclePrev<CR>", { desc = "Prev buffer tab" })
      map("n", "<leader>x", "<cmd>bdelete<CR>", { desc = "Close current buffer" })
      map("n", "<leader>h", "<cmd>BufferLineMovePrev<CR>", { silent = true, desc = "Move buffer left" })
      map("n", "<leader>l", "<cmd>BufferLineMoveNext<CR>", { silent = true, desc = "Move buffer right" })
    end,
  },

  -- Bottom status bar
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      options = {
        theme = "auto",
      },
    },
  },

  -- Pending keybind popup
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      spec = {
        { "<leader>c", group = "[C]ode" },
        { "<leader>d", group = "[D]ocument" },
        { "<leader>g", group = "[G]it" },
        { "<leader>r", group = "[R]ename" },
        { "<leader>s", group = "[S]earch" },
        { "<leader>w", group = "[W]orkspace" },
      },
    },
  },

  -- Fuzzy finder (Telescope)
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      local actions = require("telescope.actions")
      local action_state = require("telescope.actions.state")
      local readonly_regs = { ["%"] = true, ["#"] = true, ["."] = true, [":"] = true, ["="] = true }

      local function delete_register(prompt_bufnr)
        local current_picker = action_state.get_current_picker(prompt_bufnr)
        current_picker:delete_selection(function(selection)
          if not selection or readonly_regs[selection.value] then
            return false
          end
          local ok = pcall(vim.fn.setreg, selection.value:lower(), {})
          return ok
        end)
      end

      require("telescope").setup({
        pickers = {
          buffers = {
            mappings = {
              i = { ["<C-d>"] = actions.delete_buffer },
              n = { ["d"] = actions.delete_buffer },
            },
          },
          registers = {
            mappings = {
              i = { ["<C-d>"] = delete_register },
              n = { ["d"] = delete_register },
            },
          },
        },
      })
      local builtin = require("telescope.builtin")

      map("n", "<leader>sf", builtin.find_files, { desc = "[S]earch [F]iles" })
      map("n", "<leader>sg", builtin.live_grep, { desc = "[S]earch by [G]rep" })
      map("n", "<leader>sw", builtin.grep_string, { desc = "[S]earch current [W]ord" })
      map("n", "<leader>s.", builtin.oldfiles, { desc = "[S]earch Recent Files" })
      map("n", "<leader><leader>", builtin.buffers, { desc = "Find open buffers" })
      map("n", "<leader>/", builtin.current_buffer_fuzzy_find, { desc = "Search current buffer" })
      map("n", "<leader>sd", builtin.diagnostics, { desc = "[S]earch [D]iagnostics" })
      map("n", "<leader>sh", builtin.help_tags, { desc = "[S]earch [H]elp" })
      map("n", "<leader>sk", builtin.keymaps, { desc = "[S]earch [K]eymaps" })
      map("n", "<leader>sr", builtin.resume, { desc = "[S]earch [R]esume" })
      map("n", "<leader>sp", builtin.registers, { desc = "[S]earch [P]aste buffers (registers)" })
      map("n", "<leader>sc", function()
        require("cheatsheet").open()
      end, { desc = "[S]earch [C]heat sheet (grouped)" })
      map("n", "<leader>gs", builtin.git_status, { desc = "[G]it [S]tatus (modified files)" })
    end,
  },

  -- Better text objects (ci", va), yinq) & surround (saiw", sd", sr"')
  {
    "echasnovski/mini.nvim",
    version = false,
    config = function()
      require("mini.ai").setup({ n_lines = 500 })
      require("mini.surround").setup()
    end,
  },

  -- Treesitter syntax highlighting & indentation
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local ts = require("nvim-treesitter")
      ts.setup({})

      local parsers = { "c", "cpp", "lua", "vim", "vimdoc", "bash", "markdown" }
      if vim.fn.executable("tree-sitter") == 1 then
        ts.install(parsers)
      end

      vim.api.nvim_create_autocmd("FileType", {
        desc = "Enable Treesitter highlighting and indentation",
        group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
        callback = function(event)
          if pcall(vim.treesitter.start, event.buf) then
            vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },

  -- Git signs in gutter
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      signs = {
        add = { text = "+" },
        change = { text = "~" },
        delete = { text = "_" },
        topdelete = { text = "^" },
        changedelete = { text = "~" },
      },
    },
    config = function(_, opts)
      require("gitsigns").setup(opts)
      map("n", "<leader>gd", "<cmd>Gitsigns diffthis<CR>", { desc = "[G]it [D]iff current file" })
    end,
  },

  -- Autocompletion (nvim-cmp + LuaSnip)
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-path",
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")
      luasnip.config.setup({})

      cmp.setup({
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        completion = { completeopt = "menu,menuone,noinsert" },
        mapping = cmp.mapping.preset.insert({
          ["<C-n>"] = cmp.mapping.select_next_item(),
          ["<C-p>"] = cmp.mapping.select_prev_item(),
          ["<C-y>"] = cmp.mapping.confirm({ select = true }),
          ["<C-Space>"] = cmp.mapping.complete({}),
          ["<C-l>"] = cmp.mapping(function()
            if luasnip.expand_or_locally_jumpable() then
              luasnip.expand_or_jump()
            end
          end, { "i", "s" }),
          ["<C-h>"] = cmp.mapping(function()
            if luasnip.locally_jumpable(-1) then
              luasnip.jump(-1)
            end
          end, { "i", "s" }),
        }),
        sources = {
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "path" },
        },
      })
    end,
  },

  -- LSP + Mason (clangd, clang-format, codelldb)
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      { "williamboman/mason.nvim", opts = {} },
      "williamboman/mason-lspconfig.nvim",
      "WhoIsSethDaniel/mason-tool-installer.nvim",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      -- Attach LSP keymaps whenever a language server attaches
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
        callback = function(event)
          local bmap = function(keys, func, desc)
            map("n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
          end
          local ok, builtin = pcall(require, "telescope.builtin")

          bmap("gd", ok and builtin.lsp_definitions or vim.lsp.buf.definition, "Goto Definition")
          bmap("gD", vim.lsp.buf.declaration, "Goto Declaration")
          bmap("gr", ok and builtin.lsp_references or vim.lsp.buf.references, "Goto References")
          bmap("gI", ok and builtin.lsp_implementations or vim.lsp.buf.implementation, "Goto Implementation")
          bmap("K", vim.lsp.buf.hover, "Hover Documentation")
          bmap("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
          bmap("<leader>ca", vim.lsp.buf.code_action, "Code Action")
          bmap("<leader>ds", ok and builtin.lsp_document_symbols or vim.lsp.buf.document_symbol, "Document Symbols")
          bmap("<leader>ws", ok and builtin.lsp_dynamic_workspace_symbols or vim.lsp.buf.workspace_symbol, "Workspace Symbols")
        end,
      })

      local capabilities = vim.lsp.protocol.make_client_capabilities()
      local ok_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
      if ok_cmp then
        capabilities = vim.tbl_deep_extend("force", capabilities, cmp_nvim_lsp.default_capabilities())
      end

      require("mason-lspconfig").setup({
        ensure_installed = { "clangd" },
        automatic_installation = true,
      })

      require("mason-tool-installer").setup({
        ensure_installed = { "clangd", "codelldb" },
      })

      local clangd_cfg = {
        capabilities = capabilities,
        cmd = {
          "clangd",
          "--background-index",
          "--clang-tidy",
          "--header-insertion=iwyu",
          "--completion-style=detailed",
        },
      }

      vim.lsp.config("clangd", clangd_cfg)
      vim.lsp.enable("clangd")
    end,
  },

  -- Code formatting (clang-format for C/C++)
  {
    "stevearc/conform.nvim",
    opts = {
      notify_on_error = false,
      formatters_by_ft = {
        c = { "clang-format" },
        cpp = { "clang-format" },
      },
    },
    keys = {
      {
        "<leader>f",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        mode = "",
        desc = "Format buffer",
      },
    },
  },

  -- Debugging (nvim-dap + dap-ui + codelldb/LLDB)
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")

      dapui.setup()

      dap.listeners.after.event_initialized["dapui_config"] = dapui.open
      dap.listeners.before.event_terminated["dapui_config"] = dapui.close
      dap.listeners.before.event_exited["dapui_config"] = dapui.close

      local codelldb_bin = vim.fn.stdpath("data") .. "/mason/bin/codelldb"
      if vim.fn.executable(codelldb_bin) == 0 then
        codelldb_bin = vim.fn.exepath("codelldb")
      end

      dap.adapters.codelldb = {
        type = "server",
        port = "${port}",
        executable = {
          command = codelldb_bin ~= "" and codelldb_bin or "codelldb",
          args = { "--port", "${port}" },
        },
      }
      -- Alias "lldb" so VS Code .vscode/launch.json ("type": "lldb") works natively too
      dap.adapters.lldb = dap.adapters.codelldb

      local function build_current_file()
        vim.cmd("silent write")
        local file = vim.fn.expand("%:p")
        local out = vim.fn.expand("%:p:r")
        local is_c = vim.bo.filetype == "c"
        local cmd = is_c
          and { "clang", "-std=c17", "-g", "-O0", "-o", out, file }
          or { "clang++", "-std=c++23", "-g", "-O0", "-o", out, file }
        local res = vim.system(cmd, { text = true }):wait()
        if res.code ~= 0 then
          vim.notify("Build failed:\n" .. (res.stderr or ""), vim.log.levels.ERROR)
          return dap.ABORT
        end
        return out
      end

      local cpp_config = {
        {
          name = "Build & launch current file (codelldb)",
          type = "codelldb",
          request = "launch",
          program = build_current_file,
          cwd = "${fileDirname}",
          stopOnEntry = false,
        },
        {
          name = "Launch executable (codelldb)",
          type = "codelldb",
          request = "launch",
          program = function()
            return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
          end,
          cwd = "${workspaceFolder}",
          stopOnEntry = false,
        },
      }

      dap.configurations.cpp = cpp_config
      dap.configurations.c = cpp_config

      map("n", "<F5>", dap.continue, { desc = "Debug: Start/Continue" })
      map("n", "<F1>", dap.step_into, { desc = "Debug: Step Into" })
      map("n", "<F2>", dap.step_over, { desc = "Debug: Step Over" })
      map("n", "<F3>", dap.step_out, { desc = "Debug: Step Out" })
      map("n", "<leader>b", dap.toggle_breakpoint, { desc = "Debug: Toggle Breakpoint" })
      map("n", "<leader>B", function()
        dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
      end, { desc = "Debug: Set Conditional Breakpoint" })
      map("n", "<F7>", dapui.toggle, { desc = "Debug: Toggle UI" })
    end,
  },

  -- Live keystroke overlay in top-right corner (on by default; :ShowkeysToggle to hide/show)
  {
    "nvzone/showkeys",
    event = "VeryLazy",
    cmd = "ShowkeysToggle",
    opts = {
      timeout = 3,
      maxkeys = 5,
      position = "top-right",
      show_count = true,
    },
    config = function(_, opts)
      local showkeys = require("showkeys")
      showkeys.setup(opts)
      showkeys.open()
    end,
  },
}, {
  change_detection = { notify = false },
})
