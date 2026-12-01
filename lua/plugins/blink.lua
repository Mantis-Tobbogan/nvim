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
-- Signature key bindings that never fall through to insert-mode digraph
-- entry, and that RETRY while gopls is cold: right after opening a file,
-- gopls answers signature requests with an empty result (it is still
-- loading the package), which reads as "the key does nothing". Re-request
-- until the signature window is actually visible (max ~12s), then stop.
local function signature_toggle_with_warmup()
  local blink = require("blink.cmp")
  if blink.is_signature_visible() then
    blink.hide_signature()
    return true
  end
  local tries = 0
  local function attempt()
    tries = tries + 1
    blink.show_signature()
    vim.defer_fn(function()
      if tries >= 8 then return end
      if not blink.is_signature_visible() and vim.fn.mode() == "i" then
        attempt()
      end
    end, 1500)
  end
  attempt()
  return true
end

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
        ["<C-k>"] = { signature_toggle_with_warmup },
        ["<C-S-i>"] = { signature_toggle_with_warmup },
        ["<C-S-I>"] = { signature_toggle_with_warmup },
      },
      signature = {
        -- signature help is MANUAL ONLY now: ctrl+shift+i / ctrl+k show it,
        -- nothing ever pops automatically while typing. blink still auto-
        -- fires its own trigger on "(" and "," by default (that is the
        -- parameter-hint popup that kept interrupting argument entry) —
        -- every auto path is off below.
        enabled = true,
        trigger = {
          enabled = true, -- manual show_signature still works
          show_on_keyword = false,
          show_on_trigger_character = false,
          show_on_insert = false,
          show_on_insert_on_trigger_character = false,
          show_on_accept = false,
          show_on_accept_on_trigger_character = false,
        },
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
