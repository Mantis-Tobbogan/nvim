-- Go / gopls: keep inline hints out of the typing path.
--
-- LazyVim's Go extra turns on gopls' most intrusive options:
--
--   `hints.parameterNames` renders `format`, `a` as ghost text INSIDE the
--     parens at each argument slot as soon as you start entering an arg
--     (e.g. inside `fmt.Printf(...)`). It shifts around under the cursor in
--     insert mode, so you end up typing "through" it.
--   `usePlaceholders` makes accepted completions expand to
--     `Printf(format string, a ...any)` — the parameter names get pre-filled
--     inside the parens as snippet args, even when you didn't want any.
--   `completeFunctionCalls` (default true) bakes the same call/parameter text
--     into every function completion item, which completion engines then
--     preview or insert at the cursor — dim parameter text sitting exactly in
--     the space you're about to type in.
--
-- VSCode and Zed both leave these OFF by default (parity: off).
-- Assignment/composite/constant hints stay on — they annotate finished code
-- instead of sitting where you type. If hints inside struct literals
-- (`User{Name: ...}`) also bother you, add compositeLiteralFields = false.
--
-- The `setup.gopls` hook also WARMS gopls in the background: while it loads
-- the package after attach (first ~15-30s), it answers signature and
-- completion requests with empty results, which reads as "the LSP is hit or
-- miss". We poll documentSymbol until the buffer is analyzed so hints are
-- ready the moment you reach for them.
return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      gopls = {
        settings = {
          gopls = {
            hints = {
              parameterNames = false,
              functionTypeParameters = false,
            },
            usePlaceholders = false,
            completeFunctionCalls = false,
          },
        },
      },
    },
    setup = {
      gopls = function()
        vim.api.nvim_create_autocmd("LspAttach", {
          group = vim.api.nvim_create_augroup("gopls-warmup", { clear = true }),
          callback = function(args)
            local client = vim.lsp.get_client_by_id(args.data.client_id)
            if not client or client.name ~= "gopls" then return end
            local bufnr = args.buf
            local attempts = 0
            local function ping()
              attempts = attempts + 1
              if attempts > 30 then return end
              if not vim.api.nvim_buf_is_valid(bufnr) then return end
              local clients = vim.lsp.get_clients({ bufnr = bufnr, name = "gopls" })
              if #clients == 0 then return end
              local ok, uri = pcall(vim.uri_from_bufnr, bufnr)
              if not ok then return end
              clients[1]:request("textDocument/documentSymbol", { textDocument = { uri = uri } }, function(_, result)
                if result ~= nil then return end -- analyzed: gopls is warm
                vim.defer_fn(ping, 2000)
              end, bufnr)
            end
            vim.defer_fn(ping, 1000)
          end,
        })
      end,
    },
  },
}
