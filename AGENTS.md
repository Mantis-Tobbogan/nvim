# Agent rules for this repo

## Git — mandatory
- **NEVER push.** Commits stay local. The user verifies the work in their
  editors first, then explicitly confirms — only then push.
- Commit after confirmed, working changes; keep conventional-commit subjects
  with scopes (`feat(ui):`, `fix(lsp):`, …), matching `git log`.
- Never `git push --force`. Never amend pushed commits.
- The user's own uncommitted edits (e.g. `lua/config/theme.lua`-style tweaks)
  get their own separate commit, clearly labeled — never silently bundled.

## Verification discipline
- When the user reports something broken: reproduce or measure the actual
  state before claiming a fix. Synthetic harness results must be labeled as
  such — never present an unverified path as "fixed".
- Config that only loads at editor startup (nvim, VSCode, Zed) requires the
  user to restart before testing — say so explicitly every time.
