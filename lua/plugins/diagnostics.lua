-- Readability-focused diagnostics.
--
--   * curly underlines (like VSCode/Zed) so problems are visible while reading
--   * clean Nerd Font signs
--   * no inline virtual text, to keep code uncluttered
--   * current-line diagnostic messages drawn as virtual lines below the line
--     (IDE-style), word-wrapped to the window width because Neovim never
--     wraps virtual lines by itself

-- Virtual lines are extmarks and Neovim does not wrap them: a long message
-- renders as one line that gets cut off at the window edge. The renderer
-- *does* split a formatted message on newlines into proper continuation
-- lines (with tree connectors), so word-wrap here to make long gopls /
-- pyright / tsserver messages readable.
local function wrap_diagnostic_message(diagnostic)
  local msg = diagnostic.message or ""
  if msg:find("^%s*$") then
    return msg
  end

  -- Reserve room for the "\u2514\u2500\u2500\u2500\u2500 " connector drawn at the
  -- diagnostic's column, with a floor so narrow windows stay usable.
  local avail = vim.api.nvim_win_get_width(0) - (diagnostic.col or 0) - 10
  if avail < 24 then
    avail = 24
  end
  if vim.fn.strdisplaywidth(msg) <= avail then
    return msg
  end

  local lines = {}
  for para in msg:gmatch("[^\n]+") do
    local line = ""
    for word in para:gmatch("%S+") do
      -- hard-break single tokens longer than a line (URLs, hashes)
      while vim.fn.strdisplaywidth(word) > avail do
        if line ~= "" then
          table.insert(lines, line)
          line = ""
        end
        table.insert(lines, vim.fn.strcharpart(word, 0, avail))
        word = vim.fn.strcharpart(word, avail)
      end
      if line == "" then
        line = word
      elseif vim.fn.strdisplaywidth(line) + 1 + vim.fn.strdisplaywidth(word) <= avail then
        line = line .. " " .. word
      else
        table.insert(lines, line)
        line = word
      end
    end
    if line ~= "" then
      table.insert(lines, line)
    end
  end
  return table.concat(lines, "\n")
end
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
      diagnostics = {
        -- No inline text for every diagnostic, but show the message for the
        -- current line only (IDE-style, unobtrusive).
        virtual_text = false,
        virtual_lines = { current_line = true, format = wrap_diagnostic_message },
        -- Underline problems (curly) instead of hiding them entirely
        underline = { severity = { min = vim.diagnostic.severity.HINT } },
        -- Clean Nerd Font icons in the gutter
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = " ",
            [vim.diagnostic.severity.WARN] = " ",
            [vim.diagnostic.severity.INFO] = " ",
            [vim.diagnostic.severity.HINT] = " ",
          },
        },
        -- Don't update diagnostics while typing
        update_in_insert = false,
        -- Sort by severity
        severity_sort = true,
        -- Float window when you manually trigger diagnostics
        float = {
          enabled = true,
          focusable = true,
          style = "minimal",
          border = "rounded",
          source = "always",
          header = "",
          prefix = "",
        },
        -- Don't show float when jumping to diagnostics
        jump = { float = false },
      },
    },
  },
}
