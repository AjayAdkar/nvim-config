-- Grouped, fuzzy-searchable Neovim cheat sheet picker (mirrors neovim-shortcuts.pdf)
local M = {}

local DOLLAR = string.char(36)

local ENTRIES = {
  -- TELESCOPE
  { category = "TELESCOPE", key = "Space sf", desc = "Search Files" },
  { category = "TELESCOPE", key = "Space sg", desc = "Search by Grep" },
  { category = "TELESCOPE", key = "Space sw", desc = "Search current Word" },
  { category = "TELESCOPE", key = "Space s.", desc = "Search Recent Files" },
  { category = "TELESCOPE", key = "Space Space", desc = "Find open buffers (Ctrl-d close)" },
  { category = "TELESCOPE", key = "Space /", desc = "Search current buffer" },
  { category = "TELESCOPE", key = "Space sd", desc = "Search Diagnostics" },
  { category = "TELESCOPE", key = "Space sh", desc = "Search Help tags" },
  { category = "TELESCOPE", key = "Space sk", desc = "Search Keymaps" },
  { category = "TELESCOPE", key = "Space sc", desc = "Grouped Cheat Sheet" },
  { category = "TELESCOPE", key = "Space sr", desc = "Search Resume" },
  { category = "TELESCOPE", key = "Space sp", desc = "Paste buffers (Ctrl-d clear)" },
  { category = "TELESCOPE", key = "Ctrl-c / Esc Esc", desc = "Close Telescope pop-up" },

  -- DIAGNOSTICS
  { category = "DIAGNOSTICS", key = "[d / ]d", desc = "Prev / Next error" },
  { category = "DIAGNOSTICS", key = "Space q", desc = "Diagnostic Quickfix" },
  { category = "DIAGNOSTICS", key = "Esc", desc = "Clear search highlight" },
  { category = "DIAGNOSTICS", key = "Esc Esc", desc = "Exit Terminal mode" },
  { category = "DIAGNOSTICS", key = "Ctrl-h/j/k/l", desc = "Move splits (hjkl)" },
  { category = "DIAGNOSTICS", key = "Ctrl-Arrows", desc = "Move splits (arrows)" },

  -- TREE & TABS
  { category = "TREE & TABS", key = "Ctrl-n", desc = "Toggle file tree" },
  { category = "TREE & TABS", key = "Space e", desc = "Focus file tree" },
  { category = "TREE & TABS", key = "a / r / d", desc = "Tree: add / rename / del" },
  { category = "TREE & TABS", key = "f / F / S", desc = "Tree: filter / clear / search" },
  { category = "TREE & TABS", key = "Tab / S-Tab", desc = "Next / Prev file tab" },
  { category = "TREE & TABS", key = "Space x", desc = "Close current buffer" },
  { category = "TREE & TABS", key = ":BufferLineCloseOthers", desc = "Close all other tabs" },
  { category = "TREE & TABS", key = "Space h / l", desc = "Move tab left / right" },

  -- CODE & LSP
  { category = "CODE & LSP", key = "gd", desc = "Goto Definition" },
  { category = "CODE & LSP", key = "gD", desc = "Goto Declaration" },
  { category = "CODE & LSP", key = "gr", desc = "Goto References" },
  { category = "CODE & LSP", key = "gI", desc = "Goto Implementation" },
  { category = "CODE & LSP", key = "K", desc = "Hover Documentation" },
  { category = "CODE & LSP", key = "Space rn", desc = "Rename symbol" },
  { category = "CODE & LSP", key = "Space ca", desc = "Code Action" },
  { category = "CODE & LSP", key = "Space ds", desc = "Document Symbols" },
  { category = "CODE & LSP", key = "Space ws", desc = "Workspace Symbols" },
  { category = "CODE & LSP", key = "Space f", desc = "Format buffer" },

  -- COMPLETION
  { category = "COMPLETION", key = "Ctrl-n/p", desc = "Next / Prev item" },
  { category = "COMPLETION", key = "Ctrl-y", desc = "Confirm selection" },
  { category = "COMPLETION", key = "Ctrl-Space", desc = "Trigger menu" },
  { category = "COMPLETION", key = "Ctrl-l/h", desc = "Jump snippet next/prev" },

  -- MOTIONS
  { category = "MOTIONS", key = "h / j / k / l", desc = "Left / Down / Up / Right" },
  { category = "MOTIONS", key = "Alt-j / Alt-k", desc = "Move line/sel down/up" },
  { category = "MOTIONS", key = "Alt-Up / Down", desc = "Move line/sel up/down" },
  { category = "MOTIONS", key = "w / b / e", desc = "Word next / back / end" },
  { category = "MOTIONS", key = "W / B / E", desc = "WORD (space) next / back / end" },
  { category = "MOTIONS", key = "0 / ^ / " .. DOLLAR, desc = "Line start / char / end" },
  { category = "MOTIONS", key = "gg / G", desc = "File top / bottom" },
  { category = "MOTIONS", key = "%", desc = "Matching bracket" },
  { category = "MOTIONS", key = "Ctrl-o / i", desc = "Jump back / forward" },
  { category = "MOTIONS", key = "u / Ctrl-r", desc = "Undo / Redo" },
  { category = "MOTIONS", key = ".", desc = "Repeat last change" },
  { category = "MOTIONS", key = ">> / <<", desc = "Indent / Unindent" },
  { category = "MOTIONS", key = "gcc / gc", desc = "Comment line / block" },
  { category = "MOTIONS", key = '"+y / "+p', desc = "System clipboard" },
  { category = "MOTIONS", key = ":noh", desc = "Clear highlights" },
  { category = "MOTIONS", key = ":sp / :vsp", desc = "Horiz / Vert split" },

  -- EDIT & FILES
  { category = "EDIT & FILES", key = "i / a / o / A", desc = "Normal -> Insert (before/after/new/EOL)" },
  { category = "EDIT & FILES", key = "Esc / Ctrl-[", desc = "Exit Insert -> Normal mode" },
  { category = "EDIT & FILES", key = "v / V / Ctrl-v", desc = "Visual char/line/block" },
  { category = "EDIT & FILES", key = "dd / dw / d" .. DOLLAR, desc = "Delete line/word/to end" },
  { category = "EDIT & FILES", key = "y / yy / p / P", desc = "Yank sel/line / Paste" },
  { category = "EDIT & FILES", key = "ggyG", desc = "Yank entire file" },
  { category = "EDIT & FILES", key = "/text (n/N)", desc = "Search (next/prev)" },
  { category = "EDIT & FILES", key = ":e <file>", desc = "Open / create file" },
  { category = "EDIT & FILES", key = ":w / :q / :wq", desc = "Save / Quit / Both" },

  -- JUMPING
  { category = "JUMPING", key = "<N>j / <N>k", desc = "Jump N lines down / up (relative)" },
  { category = "JUMPING", key = "<N>G", desc = "Jump to exact line N" },
  { category = "JUMPING", key = "Ctrl-u / Ctrl-d", desc = "Scroll half-page up / down" },
  { category = "JUMPING", key = "{ / }", desc = "Jump prev / next blank-line block" },
  { category = "JUMPING", key = "f<c> / F<c>", desc = "Jump onto next / prev char" },
  { category = "JUMPING", key = "t<c> / T<c>", desc = "Jump before next / prev char" },
  { category = "JUMPING", key = "; / ,", desc = "Repeat f/t jump fwd / back" },

  -- GIT
  { category = "GIT", key = "Space gs", desc = "Modified files + diff preview" },
  { category = "GIT", key = "Space gd", desc = "Side-by-side diff current file" },
  { category = "GIT", key = "C (in tree)", desc = "Filter tree: git-modified only" },

  -- TEXT & SURR
  { category = "TEXT & SURR", key = 'ci" / va)', desc = "Change/Select in/around" },
  { category = "TEXT & SURR", key = "yinq", desc = "Yank inside next quote" },
  { category = "TEXT & SURR", key = 'saiw"', desc = 'Surround Add: "word"' },
  { category = "TEXT & SURR", key = 'sd"', desc = 'Surround Delete: "' },
  { category = "TEXT & SURR", key = 'sr"\'', desc = "Surround Replace: \" -> '" },
  { category = "TEXT & SURR", key = "g[q / g]q", desc = "Jump to quote start / end" },

  -- REPEAT
  { category = "REPEAT", key = ".", desc = "Repeat change (c, d, i, sa/sd/sr)" },
  { category = "REPEAT", key = "; / ,", desc = "Repeat f/F/t/T jump fwd / back" },
  { category = "REPEAT", key = "n / N", desc = "Repeat / or ? search fwd / back" },
  { category = "REPEAT", key = "@@", desc = "Repeat last macro (qq..q -> @q)" },
  { category = "REPEAT", key = "@:", desc = "Repeat last : command" },

  -- DEBUGGER
  { category = "DEBUGGER", key = "F5", desc = "Build & Debug / Continue" },
  { category = "DEBUGGER", key = "F1 / F2 / F3", desc = "Step Into / Over / Out" },
  { category = "DEBUGGER", key = "Space b / B", desc = "Breakpoint / Conditional" },
  { category = "DEBUGGER", key = "F7", desc = "Toggle Debug UI" },

  -- SHOWKEYS
  { category = "SHOWKEYS", key = ":ShowkeysToggle", desc = "Toggle key overlay (on by default)" },
}

function M.open(opts)
  local pickers = require("telescope.pickers")
  local finders = require("telescope.finders")
  local conf = require("telescope.config").values
  local entry_display = require("telescope.pickers.entry_display")
  local actions = require("telescope.actions")
  local action_state = require("telescope.actions.state")

  local displayer = entry_display.create({
    separator = "  ",
    items = {
      { width = 14 },
      { width = 23 },
      { remaining = true },
    },
  })

  local picker_opts = vim.tbl_deep_extend("force", {
    sorting_strategy = "ascending",
    layout_config = { prompt_position = "top" },
  }, opts or {})

  pickers
    .new(picker_opts, {
      prompt_title = "Neovim Cheat Sheet (Grouped)",
      finder = finders.new_table({
        results = ENTRIES,
        entry_maker = function(item)
          return {
            value = item,
            ordinal = item.category .. " " .. item.key .. " " .. item.desc,
            display = function()
              return displayer({
                { "[" .. item.category .. "]", "TelescopeResultsIdentifier" },
                { item.key, "TelescopeResultsConstant" },
                item.desc,
              })
            end,
          }
        end,
      }),
      sorter = conf.generic_sorter(picker_opts),
      attach_mappings = function(prompt_bufnr)
        actions.select_default:replace(function()
          actions.close(prompt_bufnr)
          local entry = action_state.get_selected_entry()
          if not entry or not entry.value then
            return
          end
          local item = entry.value
          if item.key:match("^:[%a_]+$") then
            vim.cmd(item.key:sub(2))
          else
            vim.notify(
              string.format("[%s] %s  ->  %s", item.category, item.key, item.desc),
              vim.log.levels.INFO
            )
          end
        end)
        return true
      end,
    })
    :find()
end

return M
