-- Markdown: read it rendered, edit it raw.
--
-- Rendering is render-markdown.nvim: it conceals the syntax and draws
-- headings, tables, callouts, checkboxes, code fences and links right in the
-- buffer. The line under the cursor still shows its raw markup
-- (anti_conceal), so editing never becomes guesswork.
--
--   <leader>mr   reading mode — fullscreen, wrapped prose, no chrome
--   <leader>um   toggle the rendered view (back to raw source)
--   <leader>mh   jump to a heading
--
-- Image embeds (`![](path)`) are rendered inline by snacks.image: kitty
-- graphics protocol (this setup runs kitty) plus ImageMagick for anything that
-- is not a PNG. Math would additionally need the latex treesitter parser and a
-- LaTeX toolchain, so formulas stay as source here.
return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown", "markdown.mdx" },
    keys = {
      {
        "<leader>um",
        function()
          require("render-markdown").buf_toggle()
        end,
        ft = "markdown",
        desc = "Toggle Rendered Markdown",
      },
      {
        "<leader>mr",
        function()
          require("config.reader").toggle()
        end,
        ft = "markdown",
        desc = "Markdown Reading Mode",
      },
      {
        "<leader>mh",
        function()
          require("config.reader").headings()
        end,
        ft = "markdown",
        desc = "Markdown Headings",
      },
    },
    opts = {
      enabled = true,
      -- Markdown only: don't try to render org/norg/rmd from other extras.
      file_types = { "markdown", "markdown.mdx" },
      -- Anything bigger is a log dump, not prose.
      max_file_size = 5.0,

      heading = {
        sign = false,
        icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
        position = "inline",
        width = "block",
        right_pad = 1,
        -- No tinted bands: the defaults link to DiffAdd/DiffText, which themes
        -- that don't ship RenderMarkdown colors (kanagawa) render as
        -- paste-green. Headings stay theme-colored text + icon instead.
        backgrounds = {},
      },

      code = {
        sign = false,
        width = "block",
        left_pad = 1,
        right_pad = 1,
        language_pad = 1,
        border = "thin",
        language_border = "─",
        above = "─",
        below = "─",
      },

      bullet = {
        icons = { "●", "○", "◆", "◇" },
        right_pad = 1,
      },

      checkbox = {
        enabled = true,
        unchecked = { icon = "󰄱 " },
        checked = { icon = "󰱒 " },
      },

      quote = { icon = "▋" },
      dash = { icon = "─", width = "full" },
      link = { enabled = true },
      html = { enabled = true },

      pipe_table = {
        preset = "round",
        cell = "padded",
        padding = 1,
      },

      -- No utftex/latex2text on this machine, so keep formulas as source text
      -- instead of silently hiding them.
      latex = { enabled = false },

      win_options = {
        conceallevel = { default = 0, rendered = 3 },
        concealcursor = { default = "", rendered = "" },
      },

      anti_conceal = {
        enabled = true,
        ignore = {
          code_background = true,
          indent = true,
          sign = true,
          virtual_lines = true,
        },
      },
    },
  },

  -- Inline images and math inside markdown/HTML.
  {
    "folke/snacks.nvim",
    opts = {
      image = {
        doc = {
          inline = true,
          max_width = 60,
          max_height = 30,
        },
        convert = { notify = true },
      },
    },
  },

  -- Kill markdownlint (MD013 line-length and friends) — prose is written
  -- freely here; the 80-column rules are noise.
  {
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      opts.linters_by_ft = opts.linters_by_ft or {}
      opts.linters_by_ft.markdown = nil
    end,
  },
}
