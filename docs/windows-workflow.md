# Windows — day to day

How this box actually gets used. Four layers, outside in:

| Layer | What owns it | Config |
|---|---|---|
| Window, tabs + panes | **WezTerm** (no tmux here — it plays tmux's part, `Ctrl+Alt+*`) | [`win/wezterm/wezterm.lua`](../win/wezterm/wezterm.lua) |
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

WezTerm plays tmux's part on this box, and now has the keybindings to match — the same `Ctrl+Alt+*` chords the Mac drives tmux with, so pane muscle memory is one set across both machines. (This config used to bind nothing at all, leaving only WezTerm's defaults, which is what the last table here still is.)

### Panes — the Ctrl+Alt set

| Key | Does | tmux equivalent on Mac |
|---|---|---|
| `Ctrl+Alt+\` | split left / right | `C-M-\` → `split-window -h` |
| `Ctrl+Alt+-` | split top / bottom (numpad `-` too) | `C-M--` → `split-window -v` |
| `Ctrl+Alt+w` | close the pane | `C-M-w` → `kill-pane` |
| `Ctrl+Alt+h/j/k/l` | move between **nvim splits or WezTerm panes** | `C-M-hjkl` → `pane-nav.sh move` |
| `Ctrl+Alt+←/↓/↑/→` | resize, 3 cells a press — nvim splits or panes | `C-M-arrows` → `pane-nav.sh resize` |
| `Ctrl+Alt+b` | fullscreen — the nvim split, or the WezTerm pane | `C-M-b` → `resize-pane -Z` |
| `Ctrl+Alt+v` | copy mode | `Prefix v` → `copy-mode` |
| right-click | paste the clipboard | `MouseDown3Pane` → paste-buffer |

Backslash is a vertical divider, the dash a horizontal one — that is the whole mnemonic. The dash is bound three times over (`-`, `phys:Minus`, `Subtract`) because the character binding alone does not fire on this machine: with Ctrl and Alt held, Windows need not hand WezTerm a character for an OEM punctuation key at all, and `phys:Minus` matches the key by position instead. `wezterm show-keys` lists the character binding regardless, so it is no help in spotting this — `wezterm --config debug_key_events=true start` plus the debug overlay (`Ctrl+Shift+L`) is what shows the event WezTerm really got. Closing asks first only when the pane still has something running in it; an idle shell just goes. Copy mode is WezTerm's own, which already has the vi keys the Mac's `copy-mode.conf` spells out by hand (`v` select, `Ctrl+v` block, `y` copy, `Enter` copy and leave).

### How one key drives two layers

`Ctrl+Alt+h/j/k/l`, the arrows and `Ctrl+Alt+b` do not care whether you are in Neovim or at a prompt. WezTerm asks the pane what its foreground process is; if that is `nvim.exe` it forwards the chord, and [`core/keymaps.lua`](../win/nvim/lua/shubu/core/keymaps.lua) moves or resizes the split. Otherwise WezTerm handles it itself.

This is the Mac's arrangement with the layers renamed — there, tmux runs [`pane-nav.sh`](../mac/tmux/scripts/pane-nav.sh) and asks the same question. Both deliberately look at the live process rather than at smart-splits.nvim's `@pane-is-vim` flag, which keeps saying "vim is here" if nvim is killed rather than quit, and takes the navigation keys with it.

Two details worth knowing when it misbehaves:

- **No edge handoff into Neovim's neighbours.** Once nvim has the pane, the key is forwarded unconditionally. At the last split, `Ctrl+Alt+l` does nothing — it does not step out into the next WezTerm pane. Same on Mac.
- **Zoom is the one intentional divergence.** On Mac `C-M-b` is always tmux zoom and maximizing an nvim split is `<leader>sm`. Here the chord is forwarded, so it is vim-maximizer inside nvim and `TogglePaneZoomState` outside. `<leader>sm` still works.

### Tabs

| Key | Does |
|---|---|
| `Ctrl+1…8` | jump straight to tab N (bound here; `base-index 1` on Mac exists for the same habit) |
| `Ctrl+Tab` / `Ctrl+Shift+Tab` | next / previous tab |
| `Ctrl+Shift+T` | new tab |
| `Ctrl+Shift+W` | close tab (asks first) |

### Still WezTerm defaults

Untouched by the config, and verified with `wezterm show-keys`:

| Key | Does |
|---|---|
| `Ctrl+Shift+1…9` | jump to tab N (the `Ctrl+1…8` above is the shorter one) |
| `Ctrl+Shift+Alt+%` / `"` | split left-right / top-bottom |
| `Ctrl+Shift+Z` | zoom the current pane, unconditionally |
| `Ctrl+Shift+P` | command palette |
| `Ctrl+Shift+F` | search the scrollback |
| `Ctrl+Shift+X` | copy mode |
| `Ctrl+Shift+C` / `V` | copy / paste |
| `Ctrl+Shift+N` | new window |
| `F11` | fullscreen |
| `Ctrl` + click | open the URL under the cursor |

**Plain `Ctrl+w`, `Ctrl+t` and `Ctrl+h/j/k/l` are still *not* bound** — lowercase `Ctrl+letter` chords reach nvim intact, which is why nvim's own window keys need no passthrough config. The chords the terminal now does take are `Ctrl+Alt+*`, `Ctrl+1…8` and `Ctrl+Tab`; of those only `Ctrl+Alt+h/j/k/l`, the arrows and `Ctrl+Alt+b` are ever handed back to nvim. Right-click is also safe: a WezTerm mouse binding is only considered while the application has *not* asked for mouse events, so right-clicking inside nvim or yazi still goes to them — the same split tmux wrote out as `#{mouse_any_flag}`.

There is no ``Ctrl+` `` scratch popup here. WezTerm has no floating overlay window, only tabs and panes, and a tab impersonating a popup is worse than not having one — so the Mac's tmux popup (`popup-term.sh`) has no counterpart and the scratch terminal on Windows is floaterm (§4).

New tabs and split panes inherit the current directory: the profile emits OSC 7 on every prompt (WezTerm ignores the OSC 9;9 that Windows Terminal used). That is what makes `Ctrl+Alt+\` land in the same repo, and it is the equivalent of tmux's `-c "#{pane_current_path}"`.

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
| `<leader>eo` | **reveal in File Explorer** — opens explorer.exe with the file selected |

Bufferline draws the tab strip at the top but has **no keys bound** — switch buffers with `<leader>fb` or harpoon, not by cycling.

### Splits

| Key | Does |
|---|---|
| `Ctrl+h/j/k/l` | move between splits — never leaves nvim |
| `Ctrl+Alt+h/j/k/l` | move between splits, **or** out into the next WezTerm pane (§2) |
| `Ctrl+Alt+←/↓/↑/→` | resize the split: narrower / taller / shorter / wider, 3 cells a press |
| `<leader>\` | back to the previous split |
| `<C-w>v` / `<C-w>s` | split vertical / horizontal |
| `<C-w>c` / `<C-w>q` | close this split (keeps the buffer) / quit it |
| `<C-w>o` | close all others — leave only this one |
| `<C-w>=` | equalize sizes |
| `<leader>sm` or `Ctrl+Alt+b` | maximize / restore one split |

`<C-w>c` is the safer habit of the two closers: on the last remaining window it refuses and says so, where `<C-w>q` quits Neovim.

Both chord sets exist on purpose. `Ctrl+hjkl` is nvim-only and always has been; `Ctrl+Alt+hjkl` is the set the terminal forwards, so it is the one that keeps going when you reach the edge of the editor and the next thing over is a shell. The resize chords are **Windows-only for now** — Mac's tmux forwards them too, but mac/nvim never mapped them, so over there they land in the editor and nothing moves.

### Opening a file into a split

nvim-tree and Telescope take the **same keys**, so the picker in front of you does not matter.

| Key | Opens | Works in |
|---|---|---|
| `<C-v>` / `<C-x>` | beside / below | both, any mode |
| `Alt+\` / `Alt+-` | beside / below | both, any mode |
| `\` / `-` | beside / below | nvim-tree always; Telescope **normal mode only** |
| `<C-t>` | new tab | both |

The mnemonic is the divider, borrowed from the pane keys in §2: a backslash is a vertical one, a dash a horizontal one. `Ctrl+Alt+\` and `Ctrl+Alt+-` split a *WezTerm pane*; drop the Ctrl and the same two characters split a *Neovim window* from a picker.

Three things worth knowing:

- **In Telescope the bare `\` and `-` need `<Esc>` first.** The prompt opens in insert mode, where they are characters going into your query and cannot be stolen. `<Esc>` drops you into normal mode and *leaves the picker up* — a second `<Esc>` is what closes it. `<C-v>`, `<C-x>` and the `Alt` pair all work without leaving insert, which is why the `Alt` pair exists at all.
- **`Alt` means the left Alt.** WezTerm treats right Alt as AltGr (`send_composed_key_when_right_alt_is_pressed` defaults to true), so on that side the chord composes into a character instead. On Mac the same pair works because `macos-option-as-alt = true` in Ghostty; without it macOS turns Option+`\` into `«`.
- **In nvim-tree, `-` displaced "Up".** nvim-tree ships `-` as `change_root_to_parent`, the inverse of `<C-]>`, with no other key bound to it. It moved to `_` — Shift and the same physical key — rather than being dropped.

The naming is inverted between the two layers, and only the keys line up: Telescope and nvim-tree follow Vim, where **"vertical" means `:vnew`** and puts the new window *beside* you. WezTerm calls that identical layout `SplitHorizontal`, and tmux `split-window -h`.

### Reveal in File Explorer

`<leader>eo` opens explorer.exe with the current file selected — the VS Code "Reveal in File Explorer" habit. In the file tree it reveals the node under the cursor instead of the tree buffer; `:Reveal` does the same thing from the command line. Three Windows details are baked into it, each recorded in the source because each was learned the hard way:

- **It never goes through the shell.** Git Bash is `vim.o.shell` here, and MSYS rewrites a leading `/select,` into a Windows path, destroying the flag. Both implementations spawn explorer.exe directly instead — `jobstart` with an argv list in [`core/keymaps.lua`](../win/nvim/lua/shubu/core/keymaps.lua), `vim.uv.spawn` with `verbatim = true` in [`plugins/nvim-tree.lua`](../win/nvim/lua/shubu/plugins/nvim-tree.lua).
- **explorer.exe wants backslashes, and exits 1 even on success.** That exit code is why this is not a `:!` command — that would print "shell returned 1" every single time.
- **Paths with spaces are the trap.** explorer.exe parses its own raw command line rather than argv, so the quoting has to come out as `/select,"C:\pathile"`. Get it wrong and explorer *still starts* — the terminal visibly loses focus — then finds nothing to select and exits without a window or an error. Silent, and easy to misread as "nothing happened".

See the rough edge below: the two implementations are not the same, and only one of them is actually live.

### Code

| Key | Does |
|---|---|
| `gd` / `gR` / `gi` / `gt` | definition / references / implementations / type def |
| `K` | hover docs |
| `<leader>ca` / `<leader>rn` | code action / rename |
| `[d` / `]d` | previous / next diagnostic |
| `<leader>d` | this line's diagnostics in a float |
| `<leader>D` | diagnostics for this file |
| `<leader>mp` | format now (works on a visual selection too) |
| `<leader>tf` | toggle format-on-save (**off by default**, matching VS Code) |
| `<leader>l` | lint now |
| `<leader>xw` / `xd` | Trouble: workspace / document diagnostics |
| `<leader>rs` | restart the LSP |

### Editing

From [`core/keymaps.lua`](../win/nvim/lua/shubu/core/keymaps.lua) rather than a plugin.

| Key | Does |
|---|---|
| `<leader>rw` | replace the word under the cursor across the file — leaves you in the command line between the slashes, waiting for the new text |
| `<leader>d` (visual) | delete the selection without touching the clipboard. In normal mode the same key is line diagnostics (above) |
| `p` (visual) | paste over the selection without yanking what it replaced |
| `J` / `K` (visual) | move the selected lines down / up |
| `Ctrl+a` | copy the whole buffer to the clipboard — normal, insert and visual |
| `Ctrl+s` | save — normal and insert |
| `<leader>cx` | `chmod +x` this file (a POSIX leftover, see §7) |

`Ctrl+a` and `Ctrl+s` are the VS Code habits, and **Windows-only** — mac/nvim has neither. `Ctrl+a` replaces Vim's own increment-number in normal and visual mode (and "insert last text" in insert mode); `g Ctrl+a` still increments in visual.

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

> The panel colours are mapped onto the Phosphor palette (`lua/shubu/phosphor.lua`) by hand. floaterm paints with NvChad base46 groups that derive from `Normal`'s background — and the colorscheme runs transparent, so without that override every panel collapses to pure black.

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
- **The two nvim trees are hand-ported copies, not shared.** Change one, port to the other. The deliberate differences: vim-tmux-navigator (Mac only), Git Bash shell + smear-cursor + reveal-in-Explorer (Windows only), the `Ctrl+Alt+arrow` resize maps (Windows only, for now), `<C-M-b>` on vim-maximizer (Windows only), the `Ctrl+a` copy-all and `Ctrl+s` save maps (Windows only), `suppressed_dirs`, and the lockfiles. The `Ctrl+Alt+hjkl` chords used to be Mac-only; they are on both machines now, forwarded by tmux there and by WezTerm here.

---

## 7. Rough edges

Known, not worth fixing unless they start to bite:

- **`<leader>eo` is defined twice, and the weaker one wins.** [`core/keymaps.lua`](../win/nvim/lua/shubu/core/keymaps.lua) sets it at startup; [`plugins/nvim-tree.lua`](../win/nvim/lua/shubu/plugins/nvim-tree.lua) sets a global one again in its `config`, which lazy.nvim runs afterwards (nothing marks that plugin lazy, so it loads during `lazy.setup`). The nvim-tree version therefore takes the key everywhere, and it is the simpler one: it hands `nvim_buf_get_name(0)` straight to explorer.exe. In a floaterm or the dashboard that name is a `term://…` URL or empty — non-empty but not a file — so explorer opens on nothing, which is exactly the failure `target_path()` in `core/keymaps.lua` exists to prevent with its "does this path exist" check and cwd fallback. That function is now only reachable through `:Reveal` and `:RevealDebug`. Worth collapsing into one implementation; keep the `core/keymaps.lua` logic and let nvim-tree's `on_attach` call it.
- **`:RevealDebug` is scaffolding.** It dumps what Reveal would do into `%TEMP%
eveal-debug.txt` and opens it in a split, because `cmdheight = 0` can flash a short error past unread. Delete it once the duplication above is sorted.
- **`<leader>u` and `<leader>y` are dead.** They're mapped to Undotree and OSCYank, neither of which is installed — nothing is pinned in `lazy-lock.json` and no plugin spec exists. They fail silently.
- **`<leader>d` is split by mode.** Normal mode is the LSP's line diagnostics; visual mode is delete-without-yanking. (It used to be both in normal mode, with the LSP's buffer-local map silently winning.)
- **`<leader>h` pauses ~1s before firing.** It's a complete mapping that's also a prefix of longer ones (`<leader>hs…` from gitsigns), so nvim waits out `timeoutlen`, which isn't set and so defaults to 1000ms. Setting `set.timeoutlen = 300` in `options.lua` would sharpen it. Replace-word-under-cursor had the same problem against `<leader>sm` and moved to `<leader>rw`.
- **`<leader>rl` does not really reload.** lazy.nvim refuses a second `setup()` ("Re-sourcing your config is not supported with lazy.nvim"), so plugin specs never re-apply; only plain options and keymaps in files `init.lua` reaches directly pick up the change. Restarting nvim is the reliable reload.
- **`<leader>cc` and `<leader>cx` are POSIX leftovers** — `php-cs-fixer` and `chmod +x` (the latter moved off `<leader>x`, which is Trouble's prefix). Harmless, but neither means anything on this machine.
- **A stray `wezterm/.claude/` sits at the repo root**, left over from before the mac/win split (the real config is `win/wezterm/`). Safe to delete.
