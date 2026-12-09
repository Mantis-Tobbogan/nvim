-- Readability-focused diagnostics.
--
--   * curly underlines (like VSCode/Zed) mark WHERE problems are while
--     reading, and gutter signs count them — presence only, nothing more
--   * NO automatic message display of any kind: not inline, not as virtual
--     lines under the line. While you are typing (incomplete calls, half-
--     written expressions) gopls flags errors immediately, and auto-shown
--     messages under the cursor were constantly interrupting
--   * the message itself is on demand: <C-W>d (native) opens the diagnostic
--     float for the cursor line; it word-wraps inside the float by itself
--   * `[d` / `]d` jump between diagnostics without showing anything
--
-- The gutter uses TWO sign columns (vim.opt.signcolumn = "yes:2"): gitsigns
-- and vim.diagnostic both place signs, and in a single column the git hunk
-- sign displaces the error sign on lines you have edited — errors would
-- vanish exactly where you are working. Two slots keep both visible, and
-- the diagnostic sign priority sits above gitsigns (default 6).
vim.opt.signcolumn = "yes:2"

return {
  -- Disable snacks notifier and dashboard
  {
    "folke/snacks.nvim",
    opts = {
      notifier = { enabled = false },
      dashboard = { enabled = false },
    },
  },

  {
    "neovim/nvim-lspconfig",
    opts = {
      -- Kill inline parameter/type hints (tsserver et al.); manual via
      -- vim.lsp.inlay_hint.enable() if ever wanted.
      inlay_hints = { enabled = false },
      diagnostics = {
        -- No message display at all — presence via underline + signs only.
        -- Read the message on demand with <C-W>d (diagnostic float).
        virtual_text = false,
        virtual_lines = false,
        -- Underline problems (curly) instead of hiding them entirely
        underline = { severity = { min = vim.diagnostic.severity.HINT } },
        -- Clean Nerd Font icons in the gutter; priority above gitsigns (6)
        -- Written as unicode escapes: literal glyphs were lost to an
        -- encoding issue and the signs rendered as blank space, making the
        -- gutter look like it "doesn't show errors"
        signs = {
          priority = 20,
          text = {
            [vim.diagnostic.severity.ERROR] = "\u{f05c}", -- 󰅚
            [vim.diagnostic.severity.WARN] = "\u{f071}", -- 󰀪
            [vim.diagnostic.severity.INFO] = "\u{f05a}", -- 󰋼
            [vim.diagnostic.severity.HINT] = "\u{f059}", -- 󰌵
          },
        },
        -- Don't update diagnostics while typing
        update_in_insert = false,
        -- Sort by severity
        severity_sort = true,
        -- Float when you ask for it (<C-W>d / vim.diagnostic.open_float)
        float = {
          enabled = true,
          focusable = true,
          style = "minimal",
          border = "rounded",
          source = "always",
          header = "",
          prefix = "",
        },
        -- Don't show float when jumping between diagnostics
        jump = { float = false },
      },
    },
  },
}
