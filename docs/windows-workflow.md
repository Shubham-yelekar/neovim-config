# Windows — day to day

How this box actually gets used. Four layers, outside in:

| Layer | What owns it | Config |
|---|---|---|
| Window + tabs | **WezTerm** (no tmux here) | [`win/wezterm/wezterm.lua`](../win/wezterm/wezterm.lua) |
| Shell + repo pickers | **PowerShell** | [`win/powershell/Microsoft.PowerShell_profile.ps1`](../win/powershell/Microsoft.PowerShell_profile.ps1) |
| Coding area | **Neovim** | [`win/nvim/`](../win/nvim/) |
| Terminals inside nvim | **floaterm** (Git Bash) | [`win/nvim/lua/shubu/plugins/floaterm.lua`](../win/nvim/lua/shubu/plugins/floaterm.lua) |

VS Code is still the main editor for long sessions. nvim is for terminal work, quick edits, and anything driven from the shell.

---

## 1. Opening up

WezTerm starts **maximized** (not fullscreen — fullscreen kills the Acrylic blur) and launches PowerShell, so the profile runs. The screen clears on start; `ff` runs fastfetch on demand.

Getting into a repo — all of these are profile functions:

| Command | Does |
|---|---|
| `r` | fuzzy-pick a git repo → `cd` into it |
| `r <words>` | same, pre-filtered |
| `rv` | pick a repo **and** open nvim there |
| **`Ctrl+g`** | runs `r` from an empty prompt |
| `s` / `sv` | same idea, but over zoxide's visited-dir history instead of repo roots |
| `v` / `v <path>` | `nvim .` / `nvim <path>` |
| `cd <path>` | zoxide — jumps by frecency, not just literal paths |
| `cdi` | zoxide's interactive picker |

`r` and `rv` scan `E:\shubham-git` and `E:\main-repos` live with `fd`, so a repo cloned a minute ago shows up without reopening the shell.

Shell habits worth remembering:

- Type a prefix, then **Up/Down** — cycles only through history starting with that prefix.
- **Right arrow** or **End** accepts the greyed-out inline suggestion.
- `ls` `ll` `la` `lt` are eza (`lt` = tree, 2 levels deep).

---

## 2. WezTerm tabs and panes

The config sets **no keybindings**, so these are WezTerm defaults. Verified with `wezterm show-keys`:

| Key | Does |
|---|---|
| `Ctrl+Shift+T` | new tab |
| `Ctrl+Shift+W` | close tab (asks first) |
| `Ctrl+Tab` / `Ctrl+Shift+Tab` | next / previous tab |
| `Ctrl+Shift+1…9` | jump straight to tab N |
| `Ctrl+Shift+Alt+%` | split pane left/right |
| `Ctrl+Shift+Alt+"` | split pane top/bottom |
| `Ctrl+Shift+Z` | zoom the current pane |
| `Ctrl+Shift+P` | command palette |
| `Ctrl+Shift+F` | search the scrollback |
| `Ctrl+Shift+X` | copy mode (vi keys; `Ctrl+c` or `Ctrl+g` to leave) |
| `Ctrl+Shift+C` / `V` | copy / paste |
| `Ctrl+Shift+N` | new window |
| `F11` | fullscreen |

**Plain `Ctrl+w`, `Ctrl+t`, `Ctrl+h/j/k/l` are *not* bound by WezTerm** — the only lowercase `Ctrl+letter` bindings live inside copy mode. So every chord nvim wants reaches nvim intact. That's why the nvim window keys work without any passthrough config.

New tabs and split panes inherit the current directory: the profile emits OSC 7 on every prompt (WezTerm ignores the OSC 9;9 that Windows Terminal used).

**Tabs vs. floaterm — how to pick:** a WezTerm tab is a separate shell with its own scrollback, survives nvim restarts, and is where long-lived things belong (Claude Code, a dev server you watch, a second repo). floaterm is *inside* one nvim instance, scoped to that project, and is where you want the editor's yank/paste and file paths. Rule of thumb: **one WezTerm tab per repo or per Claude session; floaterm for anything belonging to the file you're editing.**

---

## 3. The coding area (nvim)

Leader is **Space**. `:WhichKey` or just pressing `<leader>` and waiting shows the menu.

### Moving around

| Key | Does |
|---|---|
| `<leader><leader>` | **Quick Open** — fuzzy file search (the VS Code `Ctrl+P` habit) |
| `<leader>ff` / `fg` | find files / live grep |
| `<leader>fb` / `f.` | open buffers / recent files |
| `<leader>fw` / `f/` | grep word under cursor / fuzzy-find in this buffer |
| `<leader>fr` | resume the last picker |
| `<leader>fn` | jump into the nvim config itself |
| `<leader>ft` / `fd` | todos / diagnostics |
| `<leader>a` | harpoon: pin this file |
| `<leader>h` | harpoon: the pinned-files menu |
| `<leader>1…4` | jump to pinned file 1–4 |
| `<leader>ee` / `ef` | file tree / file tree focused on current file |

Bufferline draws the tab strip at the top but has **no keys bound** — switch buffers with `<leader>fb` or harpoon, not by cycling.

### Splits

| Key | Does |
|---|---|
| `Ctrl+h/j/k/l` | move between splits |
| `<leader>\` | back to the previous split |
| `<C-w>v` / `<C-w>s` | split vertical / horizontal |
| `<C-w>q` / `<C-w>o` | close this split / close all others |
| `<C-w>=` | equalize sizes |
| `<leader>sm` | maximize / restore one split |

### Code

| Key | Does |
|---|---|
| `gd` / `gR` / `gi` / `gt` | definition / references / implementations / type def |
| `K` | hover docs |
| `<leader>ca` / `<leader>rn` | code action / rename |
| `[d` / `]d` | previous / next diagnostic |
| `<leader>D` | diagnostics for this file |
| `<leader>mp` | format now (works on a visual selection too) |
| `<leader>tf` | toggle format-on-save (**off by default**, matching VS Code) |
| `<leader>l` | lint now |
| `<leader>xw` / `xd` | Trouble: workspace / document diagnostics |
| `<leader>rs` | restart the LSP |

### Git

`<leader>gg` opens **LazyGit** full-screen — that's the main git surface. Inline, gitsigns gives `<leader>hs`/`hr` (stage/reset hunk), `hp` (preview), `hb` (blame line), `hB` (toggle inline blame), `hd`/`hD` (diff this file / against the previous commit).

### Sessions

Auto-restore is **off** — nvim always opens on the dashboard.

| Key | Does |
|---|---|
| `<leader>ws` | save this folder's session |
| `<leader>wr` | restore this folder's session |
| `<leader>wf` | pick from all saved sessions (`Ctrl+d` deletes) |
| `<leader>wd` / `<leader>wt` | delete a session / toggle auto-save |

`<leader>wr` and `<leader>wf` are also buttons on the dashboard.

---

## 4. The floating terminal — yes, it's here

floaterm, in [`win/nvim/lua/shubu/plugins/floaterm.lua`](../win/nvim/lua/shubu/plugins/floaterm.lua). It replaced toggleterm on both machines. It runs **Git Bash**, not PowerShell — project commands (`npm test`, dev servers) are written for a POSIX shell, and `options.lua` hunts for `bash.exe` under `Program Files`, `Program Files (x86)` and `%LOCALAPPDATA%\Programs\Git`.

**`Ctrl+\`** toggles it from anywhere — normal mode *and* terminal mode. It's a float at 80% × 85% of the editor. Toggling away does **not** kill anything; a dev server keeps running.

It ships with **three named terminals** already set up:

| # | Name | For |
|---|---|---|
| 1 | `Terminal` | ad-hoc commands |
| 2 | `Server` | the dev server you leave running |
| 3 | `Tests` | test watcher |

Managing them:

| Key | Does |
|---|---|
| `Ctrl+\` | toggle the float (normal + terminal mode) |
| `Ctrl+h` | open the sidebar (the terminal list) |
| `1` / `2` / `3` | from the sidebar, jump straight to that terminal |
| `a` | add another terminal |
| `e` | rename one |
| `Ctrl+j` / `Ctrl+k` | cycle terminals *without* opening the sidebar |

Getting text in and out — this is the part worth memorizing, because the obvious keys don't work here:

| Key | Does | Why it's custom |
|---|---|---|
| `Ctrl+v` (or `Ctrl+Shift+v`) | paste | `Ctrl+v` is readline's quoted-insert, so bash swallows it; this routes through nvim's own paste, bracketed-paste and all |
| **`Esc` `Esc`** | leave terminal mode | the built-in `Ctrl+\ Ctrl+n` can't work — `Ctrl+\` is a complete mapping and fires first |
| `Esc` | back into terminal mode | |
| then `v` … `y` | select and yank terminal output like any buffer | |

A single `Esc` still reaches the shell after a short pause, and the Alt chords (`Esc f`, `Esc b`, `Esc .`) are unaffected.

> The panel colours are mapped onto catppuccin by hand. floaterm paints with NvChad base46 groups that derive from `Normal`'s background — and the colorscheme runs transparent, so without that override every panel collapses to pure black.

---

## 5. Claude Code sessions

Currently **2.1.295**, installed via npm (`/c/Program Files/nodejs/claude`), on the **company plan via OAuth** — not the API key the Mac uses. Don't copy auth notes between the two; see [`claude-code-mac.md`](claude-code-mac.md) for the Mac side.

From `~/.claude/settings.json`: model **opus-5** at **high** effort, with the `figma` and `mattpocock-skills` plugins enabled.

| Command | Does |
|---|---|
| `claude` | new session in the current directory |
| `claude -c` | continue the most recent conversation |
| `claude -r` | resume — picker over past sessions |
| `claude -r --fork-session` | resume but branch off, leaving the original intact |
| `claude --model <id>` | override the model for one session |
| `/resume` | the same picker, from inside a running session |

Because sessions are keyed to the directory, **`cd` into the repo first** (`r` or `Ctrl+g`) — then `claude -c` picks up where you left off in that project.

Session state lives in `~/.claude/` (`projects/`, `sessions/`, `history.jsonl`, `plans/`). Worth knowing it's there; nothing to edit by hand.

Where to run it: a **dedicated WezTerm tab** rather than a floaterm. It's long-lived, it owns its scrollback, and it shouldn't die when you close nvim. The VS Code extension is the other option when you're already editing there.

---

## 6. Editing the config

`%LOCALAPPDATA%\nvim` is a **symlink to `win/nvim`** in this repo — editing the repo *is* editing the live config. No copy step.

- `<leader>fn` opens the config from inside nvim; `<leader>rl` re-sources `init.lua`.
- After `:Lazy update`, commit the changed `win/nvim/lazy-lock.json`.
- **The two nvim trees are hand-ported copies, not shared.** Change one, port to the other. Six differences are deliberate: the tmux chords + vim-tmux-navigator (Mac), Git Bash shell + smear-cursor (Windows), `suppressed_dirs`, and the lockfiles.

---

## 7. Rough edges

Known, not worth fixing unless they start to bite:

- **`<leader>u` and `<leader>y` are dead.** They're mapped to Undotree and OSCYank, neither of which is installed — nothing is pinned in `lazy-lock.json` and no plugin spec exists. They fail silently.
- **`<leader>d` does two things.** Globally it's delete-without-yanking; in any buffer with an LSP attached the buffer-local map wins and it shows the line's diagnostics instead. Visual-mode `<leader>d` still deletes.
- **`<leader>h` and `<leader>s` pause ~1s before firing.** Both are complete mappings that are also prefixes of longer ones (`<leader>hs…` from gitsigns, `<leader>sm` from vim-maximizer), so nvim waits out `timeoutlen`, which isn't set and so defaults to 1000ms. Setting `set.timeoutlen = 300` in `options.lua` would sharpen it.
- **`<leader>cc` and `<leader>x` are POSIX leftovers** — `php-cs-fixer` and `chmod +x`. Harmless, but neither means anything on this machine.
- **A stray `wezterm/.claude/` sits at the repo root**, left over from before the mac/win split (the real config is `win/wezterm/`). Safe to delete.
