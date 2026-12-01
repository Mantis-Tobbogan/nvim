-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
--
-- This file is the *Neovim side* of the shared keymap spec
-- (../keymaps.json). VSCode and Zed are ports of the same table, so a key
-- means the same thing in all three editors.
-- Run `python3 scripts/check-parity.py` to verify all three.

-- ---------------------------------------------------------------------------
-- Clipboard
--
-- Neovim keeps its registers separate from the system clipboard
-- (see lua/config/options.lua: vim.opt.clipboard = ""), so the crossing
-- points are explicit:
--   <C-c>     yank to the system clipboard
--   <C-S-v>   paste from the system clipboard
-- ---------------------------------------------------------------------------
vim.keymap.set({ "n", "v" }, "<C-c>", [["+y]])
vim.keymap.set("n", "<C-c>", [["+Y]])
vim.keymap.set("n", "<C-S-v>", [["+P]])

-- ---------------------------------------------------------------------------
-- Explorer panel
--
-- LazyVim binds <leader>E to "neo-tree in the cwd". The shared spec uses
-- <leader>E for "toggle the explorer panel" (VSCode: toggle sidebar,
-- Zed: toggle left dock). <leader>fE keeps the LazyVim behaviour, so
-- nothing is lost.
-- ---------------------------------------------------------------------------
vim.keymap.set("n", "<leader>E", function()
  require("neo-tree.command").execute({ action = "toggle", source = "current" })
end, { desc = "Toggle Explorer Panel" })

-- ---------------------------------------------------------------------------
-- Quick terminal & VSCode-style comment toggling
--
-- LazyVim puts the terminal toggle on <C-/> (and a <C-_> alias, because many
-- terminals send C-_ for Ctrl-/) and leaves commenting on `gcc` only.
-- VSCode and Zed use ctrl+` for the terminal and ctrl+/ for commenting, so
-- swap to match the shared spec (keymaps.json):
--   <C-`>  toggle the floating terminal (root dir), normal + terminal mode
--   <C-/>  toggle comment: line in normal mode, selection in visual mode
--          (<C-_> kept as an alias for terminals without the kitty protocol)
-- Inside the floating terminal, snacks' buffer-local <C-/> hide key still
-- wins over the global mapping, so both keys close the terminal.
-- ---------------------------------------------------------------------------
-- Remove LazyVim's terminal bindings first (present as of LazyVim v15).
pcall(vim.keymap.del, { "n", "t" }, "<C-/>")
pcall(vim.keymap.del, { "n", "t" }, "<C-_>")

vim.keymap.set({ "n", "t" }, "<C-`>", function()
  Snacks.terminal.focus(nil, { cwd = LazyVim.root() })
end, { desc = "Terminal (Root Dir)" })

local function toggle_comment_line()
  require("Comment.api").toggle.linewise.current()
end
local function toggle_comment_visual()
  vim.api.nvim_feedkeys(
    vim.api.nvim_replace_termcodes("<ESC>", true, false, true),
    "n",
    false
  )
  require("Comment.api").toggle.linewise(vim.fn.visualmode())
end
vim.keymap.set("n", "<C-/>", toggle_comment_line, { desc = "Toggle Comment (line)" })
vim.keymap.set("n", "<C-_>", toggle_comment_line, { desc = "Toggle Comment (line)" })
vim.keymap.set("x", "<C-/>", toggle_comment_visual, { desc = "Toggle Comment (selection)" })
vim.keymap.set("x", "<C-_>", toggle_comment_visual, { desc = "Toggle Comment (selection)" })

-- <C-S-i> in normal mode mirrors gK (insert mode is bound by blink —
-- see lua/plugins/blink.lua). Spec: lsp.signature.insert.
-- Both shift-case spellings bound (see note in lua/plugins/blink.lua).
--
-- gopls answers signature help with an EMPTY result while it is still
-- loading the project after attach (first ~15-30s), which surfaces as
-- "No signature help available". Retry quietly until a signature float
-- is actually visible, so the hint appears the moment gopls is warm.
local function signature_help_wait_for_gopls()
  vim.lsp.buf.signature_help()
  local attempts = 0
  local function retry()
    attempts = attempts + 1
    if attempts > 8 then return end
    vim.defer_fn(function()
      local float_visible = false
      for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        local ok, cfg = pcall(vim.api.nvim_win_get_config, w)
        if ok and cfg and cfg.relative ~= "" then float_visible = true end
      end
      if not float_visible then
        vim.lsp.buf.signature_help()
        retry()
      end
    end, 2500)
  end
  retry()
end
vim.keymap.set("n", "<C-S-i>", signature_help_wait_for_gopls, { desc = "Signature Help" })
vim.keymap.set("n", "<C-S-I>", signature_help_wait_for_gopls, { desc = "Signature Help" })
