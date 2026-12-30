# Plugin smoke tests

What to press after `:Lazy update`, and what should happen. Run the tier that matches what moved; don't run all of it every time.

The whole point is that this gets *done*, so it is ordered by how likely a thing is to break and how fast it is to check. Tier 1 is five minutes and catches almost everything. Tiers 2 and 3 are for bigger batches.

No checkboxes on purpose — ticking them would leave the repo dirty and this file is meant to be read, not edited.

Rollback and commit steps are at the bottom; the lockfile rule is also noted in [`README.md`](../README.md).

---

## 0. Before you touch anything

The lockfile is the rollback, so it has to be the only dirty file:

```powershell
git status --short          # want: nothing, or only lazy-lock.json
```

If other files are modified, commit them first. Otherwise a rollback takes your config edits with it.

---

## 1. Automated pre-flight

Run these before the manual pass. They take seconds and catch hard failures, so you don't waste a manual pass on a config that won't even load.

```bash
# 1. which plugins actually moved -- this is your bisect map
git diff -U0 win/nvim/lazy-lock.json | grep "^+" | grep -oE '"[^"]+": \{'

# 2. does opening a real file throw? fires BufReadPre:
#    lspconfig, treesitter, gitsigns, conform, nvim-lint, indent, comment, surround
nvim --headless win/nvim/lua/shubu/plugins/telescope.lua +qa
#    want: exit 0, no output at all

# 3. health
nvim --headless "+checkhealth lazy vim.treesitter nvim-treesitter mason" +qa
```

**Known-benign noise in `checkhealth`** — do not chase these:

| Message | Why it's fine |
|---|---|
| `luarocks not installed` | lazy prints `no plugins require luarocks` directly above it |
| `wget / 7z / Go / cargo / Ruby / java / julia: not available` | mason installer backends for languages not in use here |
| `found existing packages at site\pack\core` | Neovim 0.12 creates that dir for its built-in `vim.pack`; it is empty |

**Not benign** — `tree-sitter-cli not found` means new parsers can't be built (`branch = "main"` builds from source). Existing parsers keep working. Fix: `npm install -g tree-sitter-cli`.

---

## 2. Tier 1 — the five-minute pass

Run this after **every** update. Open a real TypeScript React file in a real project, not a scratch buffer — half these tests need an LSP root and a `node_modules`.

| # | Press / do | Should happen | Plugin |
|---|---|---|---|
| 1 | Open a `.tsx` file | Syntax colours, not plain white text | **nvim-treesitter** |
| 2 | Type `<div` then `>` | Closes to `<div></div>` | **nvim-ts-autotag** |
| 3 | `:LspInfo` (or `<leader>li`) | `ts_ls` attached, no errors | **nvim-lspconfig · mason-lspconfig** |
| 4 | `K` on a symbol | Hover docs float appears | lspconfig |
| 5 | `gd` on an import | Telescope opens / jumps to definition | lspconfig + telescope |
| 6 | Insert mode, type 3+ chars | Completion popup with LSP items **and** pictograms | **nvim-cmp · cmp-nvim-lsp · lspkind** |
| 7 | Type a snippet prefix, `<Tab>` | Snippet expands, `<Tab>` jumps between fields | **LuaSnip · friendly-snippets** |
| 8 | Break something (`cosnt x = 1`) | Red diagnostic appears within a second of `:w` | **nvim-lint · eslint_d** |
| 9 | Mangle indentation, `:w` | Prettier reformats on save | **conform.nvim** |
| 10 | `<leader>tf`, then `:w` | Notify says `Format on save: OFF`, and it does not format | conform |
| 11 | `<leader>ff` | File picker, typing filters, `<CR>` opens | **telescope · fzf-native** |
| 12 | `<leader>fg` | Live grep returns results | telescope |
| 13 | `<leader>ee` | File tree opens with icons and git colours | **nvim-tree · web-devicons** |
| 14 | **In the tree:** `r` on a `.ts` file, rename it | Imports in *other* files update automatically | **nvim-lsp-file-operations** |
| 15 | `<C-\>` | Floating Git Bash terminal opens; `<C-\>` again closes it | **floaterm** |

Test 14 is the easiest to miss and the easiest to lose silently — nothing errors when it stops working, your imports just quietly go stale. Always do it.

---

## 3. Tier 2 — navigation, git, UI

Run when more than a handful of plugins moved, or when Tier 1 showed anything odd.

### Git

| Press | Should happen | Plugin |
|---|---|---|
| Open a file with uncommitted edits | Green/red/orange signs in the gutter | **gitsigns** |
| `]h` / `[h` | Jump between hunks | gitsigns |
| `<leader>hp` | Hunk preview float | gitsigns |
| `<leader>hb` | Full blame for the line | gitsigns |
| `<leader>hs` then `<leader>hu` | Stage hunk, then unstage it | gitsigns |
| `<leader>gg` | LazyGit opens full-screen, `q` exits cleanly | **lazygit.nvim** |

### Finding things

| Press | Should happen | Plugin |
|---|---|---|
| `<leader><leader>` | Quick-open file picker | telescope |
| `<leader>fb` / `<leader>f.` | Buffers / recent files | telescope |
| `<leader>fw` | Greps the word under the cursor | telescope |
| `<leader>fd` | Diagnostics list | telescope |
| `<leader>fr` | Re-opens the previous picker with its query | telescope |
| `<leader>ft` | Todo list — needs a `TODO:` comment in the file | **todo-comments** + telescope |
| `]t` / `[t` | Jump between todo comments | todo-comments |

### Diagnostics and lists

| Press | Should happen | Plugin |
|---|---|---|
| `<leader>xd` | Trouble opens with this file's diagnostics | **trouble.nvim** |
| `<leader>xw` | Workspace diagnostics | trouble |
| `<leader>xt` | Todos in Trouble | trouble + todo-comments |
| `<leader>D` / `<leader>d` | Buffer diagnostics / line diagnostic float | lspconfig |
| `]d` / `[d` | Next / previous diagnostic | lspconfig |

### Files, buffers, sessions

| Press | Should happen | Plugin |
|---|---|---|
| `<leader>ef` | Tree opens with the current file revealed | nvim-tree |
| In tree: `\` and `-` | Open in vertical / horizontal split | nvim-tree |
| In tree: `<leader>eo` | File Explorer opens **with the file selected** | `core/keymaps.lua` |
| Open 3+ files | Tab bar across the top | **bufferline** |
| `<leader>a` then `<leader>h` | Add to harpoon, then see it in the menu | **harpoon2** |
| `<leader>1` … `<leader>4` | Jump to harpoon slots | harpoon2 |
| `<leader>ws` then `<leader>wr` | Save session, reopen nvim, restore it | **auto-session** |
| `<leader>wf` | Session picker lists saved sessions | auto-session |
| `<leader>sm` | Split maximizes, press again to restore | **vim-maximizer** |

### LSP actions

| Press | Should happen | Plugin |
|---|---|---|
| `<leader>ca` | Code action menu (try it on an unused import) | lspconfig |
| `<leader>rn` | Rename prompt, updates every reference | lspconfig |
| `gR` / `gi` / `gt` | References / implementations / type definitions | lspconfig + telescope |
| `<leader>rs` | LSP restarts and re-attaches | lspconfig |

---

## 4. Tier 3 — glance and go

You will notice most of these without testing. Scan the list when a big batch lands.

| Check | Plugin |
|---|---|
| Phosphor greens everywhere, icons included (no brand colours), background still transparent | **nvim-web-devicons** (`color_icons = false`) |
| Status line shows mode, branch, diagnostics | **lualine** |
| Indent guides visible in nested code | **indent-blankline** |
| Cursor leaves a smear when moving (Windows only) | **smear-cursor** |
| `nvim` with no args → Alpha dashboard | **alpha-nvim** (`greet.lua`) |
| Hold `<leader>` ~1s → which-key popup, entries have real descriptions not raw keymaps | **which-key** |
| `<leader>rn` prompt is a styled float, not the bare command line | **dressing** |
| Type `(` in insert → `()` with cursor inside | **nvim-autopairs** |
| Inside `()`, press `<Tab>` → cursor jumps past the bracket | **tabout** |
| `ysiw"` wraps a word in quotes; `cs"'` changes them | **nvim-surround** |
| Yank a word, then `s` + motion over another → replaced, clipboard intact | **substitute.nvim** |
| `gcc` comments a line, `gc` in visual comments a block | **Comment.nvim** |
| `gcc` **inside JSX** gives `{/* */}`, not `//` | **ts-context-commentstring** |
| Yanking briefly highlights the text | built-in autocmd |

---

## 5. If something broke

Bisect backwards instead of re-updating one at a time:

```powershell
git diff win/nvim/lazy-lock.json      # which plugins moved, from and to which commit
```

Roll back one suspect, keeping everything else current:

```vim
:Lazy restore nvim-cmp
```

Roll back everything:

```powershell
git checkout -- win/nvim/lazy-lock.json
```
```vim
:Lazy restore
```

Useful while diagnosing:

| Command | Shows |
|---|---|
| `:Lazy log` | Commits each plugin just received |
| `<CR>` on a plugin in `:Lazy` | Why it loaded, its commit, its dependencies |
| `:Lazy profile` | Startup cost — for "it got slow" rather than "it broke" |
| `:messages` | Errors that flashed past (`cmdheight = 0` hides them) |

---

## 6. When it passes

Give it a day or two of real use first — most breakage is a keymap that silently stopped firing, not a stack trace on startup.

```powershell
git commit win/nvim/lazy-lock.json -m "win: update plugins"
```

Then repeat on the other machine. **The two lockfiles are independent** and already sit on different commits, so a pass on Windows does not carry over to the Mac.

### Platform deltas

| | Windows | Mac |
|---|---|---|
| Split navigation out of nvim | WezTerm handoff in `core/keymaps.lua` — `Ctrl+Alt+hjkl` should cross into a WezTerm pane at the layout edge | **vim-tmux-navigator** — same chord should cross into a tmux pane |
| Cursor trail | smear-cursor | not installed |
| Terminal inside nvim | floaterm → Git Bash | floaterm → zsh |
