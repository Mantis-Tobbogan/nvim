-- blink.cmp: nothing renders inline at the cursor.
--
-- LazyVim enables blink's `ghost_text` (inline preview of the selected
-- completion item, drawn as virtual text right after the cursor). Combined
-- with gopls' `completeFunctionCalls` (see lua/plugins/go.lua), the preview
-- contains the function's call text — so typing `fmt.Printf(` gets dim
-- `()` / parameter fragments rendered inside the parens, exactly in the
-- space you're about to type in.
--
-- VSCode and Zed never render completion previews inline (parity: off).
-- The completion menu itself is untouched — it keeps auto-popping as before.
return {
  {
    "saghen/blink.cmp",
    opts = {
      keymap = {
        -- blink's "enter" preset (LazyVim default) has no show_signature
        -- binding; keep an on-demand toggle next to the auto-trigger.
        -- <C-S-i> is the shared spec key (lsp.signature.insert).
        -- NOTE: no "fallback" here — falling through would hit insert-mode
        -- digraph entry (Ctrl+K) and swallow the next characters typed.
        -- Both shift-case spellings are bound: nvim treats <C-S-i> (byte-128
        -- seq) and <C-S-I> (kitty-protocol decode of Ctrl+Shift+I) as
        -- distinct keys, and different terminals deliver different forms.
        ["<C-k>"] = { "show_signature", "hide_signature" },
        ["<C-S-i>"] = { "show_signature", "hide_signature" },
        ["<C-S-I>"] = { "show_signature", "hide_signature" },
      },
      completion = {
        -- nothing auto-enters the buffer while you type: the menu never
        -- preselects and selecting never inserts until you accept
        list = { selection = { preselect = false, auto_insert = false } },
        ghost_text = { enabled = false },
      },
    },
  },
}
