-- Markdown reading mode.
--
-- Reading markdown should feel like reading a document, not like editing
-- markup. `<leader>mr` takes over the whole editor: no numbers, no statusline,
-- no indent guides, soft-wrapped prose, and render-markdown's anti-conceal
-- turned off so the cursor line does not flash raw markup back at you. Your
-- window layout is untouched underneath and restored when you leave.
--
-- The same machinery powers `<leader>mh` (jump to a heading) so long documents
-- stay navigable.
local M = {}

-- Same icon ramp as render-markdown uses for headings.
local heading_icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " }

local function is_markdown(buf)
  local ft = vim.bo[buf].filetype
  return ft == "markdown" or ft == "markdown.mdx"
end

--- Re-resolve render-markdown's per-buffer config, optionally overriding it.
--- render-markdown caches config per buffer, so drop the cache first.
---@param buf integer
---@param win? integer
---@param override? table
local function reparse(buf, win, override)
  local state = require("render-markdown.state")
  state.cache[buf] = nil
  require("render-markdown").render({ buf = buf, win = win, config = override })
end

-- How much of the editor width the pane takes: 1 = fullscreen, 0.7 = 70%, or
-- an absolute column count like 95 if you want a capped line length. Height
-- always fills the editor.
local WIDTH = 1

function M.open()
  local buf = vim.api.nvim_get_current_buf()
  if not is_markdown(buf) then
    return vim.notify("Reading mode is for markdown buffers", vim.log.levels.WARN)
  end
  if require("zen-mode.view").is_open() then
    return
  end

  -- Reading implies rendered, regardless of the last toggle state.
  require("render-markdown").buf_enable()
  -- Render into the zen window as soon as it exists.
  require("zen-mode").open({
    window = {
      width = WIDTH,
      height = 1,
      backdrop = 1,
      options = {
        wrap = true,
        linebreak = true,
        breakindent = true,
        showbreak = "  ",
        number = false,
        relativenumber = false,
        signcolumn = "no",
        foldcolumn = "0",
        statuscolumn = "",
        winbar = "",
        cursorline = false,
        cursorcolumn = false,
        spell = false,
        list = false,
        -- keep markup concealed in every mode, not just normal
        concealcursor = "nvic",
      },
    },
    plugins = {
      twilight = { enabled = false },
      gitsigns = { enabled = false },
      options = { enabled = true, ruler = false, showcmd = false, laststatus = 0 },
    },
    on_open = function(win)
      -- The transparent theme leaves zen-mode's backdrop see-through, so the
      -- buffer behind the pane ghosts through around it. Paint the backdrop
      -- with the glass surface (see config/theme.lua: ZenBg).
      local bg = require("zen-mode.view").bg_win
      if bg and vim.api.nvim_win_is_valid(bg) then
        vim.wo[bg].winhl = "Normal:ZenBg,NormalFloat:ZenBg,EndOfBuffer:ZenBg,FloatBorder:ZenBg"
        -- The backdrop is an empty scratch buffer; its own "1" line number
        -- would otherwise sit in the top-left corner of the screen.
        vim.wo[bg].number = false
        vim.wo[bg].relativenumber = false
        vim.wo[bg].signcolumn = "no"
        vim.wo[bg].foldcolumn = "0"
        vim.wo[bg].statuscolumn = ""
      end
      -- Indent guides are code chrome; a scope bar down the freshly blank
      -- lines of prose reads like a block quote. Drop them for the pane.
      vim.b[buf].snacks_indent = false

      reparse(buf, win, {
        -- No raw markup flashing on the cursor line while reading.
        anti_conceal = { enabled = false },
        -- conceal in every mode, not just when the cursor is elsewhere
        win_options = { concealcursor = { rendered = "nvic" } },
      })
    end,
    on_close = function()
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(buf) then
          vim.b[buf].snacks_indent = nil
          reparse(buf, nil, nil)
        end
      end)
    end,
  })
end

function M.close()
  require("zen-mode").close()
end

function M.toggle()
  local view = require("zen-mode.view")
  if view.is_open() then
    view.close()
  else
    M.open()
  end
end

--- Flat list of this buffer's headings, deepest-nested indented.
---@param buf integer
---@return table[]
local function collect_headings(buf)
  local ok, parser = pcall(vim.treesitter.get_parser, buf, "markdown")
  if not ok or not parser then
    return {}
  end
  parser:parse(true)

  local query = vim.treesitter.query.parse("markdown", [[
    (atx_heading) @heading
    (setext_heading) @heading
  ]])

  local items = {}
  local seen = {}
  for _, node in query:iter_captures(parser:parse()[1]:root(), buf) do
    local row = node:range()
    if not seen[row] then
      seen[row] = true
      local line = (vim.treesitter.get_node_text(node, buf):gsub("\n.*", ""))
      local level, title
      if node:type() == "atx_heading" then
        local hashes = line:match("^(#+)") or "#"
        level = #hashes
        title = (line:gsub("^#+%s*", ""):gsub("%s*#+%s*$", ""))
      else
        level = line:match("^%s*=") and 1 or 2
        title = vim.trim(line)
      end
      if title ~= "" then
        items[#items + 1] = {
          buf = buf,
          pos = { row + 1, 0 },
          text = ("%s%s%s"):format(
            string.rep("  ", level - 1),
            heading_icons[math.min(level, #heading_icons)],
            title
          ),
          level = level,
        }
      end
    end
  end
  return items
end

function M.headings()
  local buf = vim.api.nvim_get_current_buf()
  if not is_markdown(buf) then
    return vim.notify("Heading search is for markdown buffers", vim.log.levels.WARN)
  end

  local items = collect_headings(buf)
  if #items == 0 then
    return vim.notify("No headings in this buffer", vim.log.levels.INFO)
  end

  Snacks.picker.pick({
    title = "Markdown Headings",
    items = items,
    format = "text",
    preview = "file",
  })
end

return M
