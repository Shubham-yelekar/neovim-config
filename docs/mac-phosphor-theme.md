# Mac: Phosphor theme + OpenMono Nerd

Windows moved to **Phosphor**, a green-on-soft-black palette where everything is one hue and importance is shown by brightness, with **OpenMono Nerd** as the font. This guide brings the Mac (Ghostty, tmux, Neovim, the prompt) to the same look. Nothing under `mac/` has been changed yet. You do it by following these steps on the Mac.

Each section can be done on its own. If you stop halfway, whatever you've already finished keeps working.

| Part | Effort | What changes |
|---|---|---|
| [1. Font](#1-font) | 2 min | install OpenMono Nerd |
| [2. Neovim](#2-neovim) | 2 min | copy the shared files over from `win/nvim` |
| [3. Ghostty](#3-ghostty) | 3 min | new theme file, font, cursor |
| [4. tmux](#4-tmux) | 10 min | drop the Catppuccin plugin, flat status bar, scripts |
| [5. Prompt](#5-prompt) | 1 min | nothing for oh-my-posh; one `sed` for the p10k fallback |
| [6. Check and commit](#6-check-and-commit) | 2 min | |

The palette, for reference. It's the same in every file below:

| Role | Hex | Used for |
|---|---|---|
| `void` | `#040604` | darkest chrome |
| `bg` | `#070a08` | terminal background (soft black) |
| `bg1` | `#082014` | raised panels, active tab |
| `bg2` | `#0e2d1c` | prompt bar, faint fills |
| `bg3` | `#16402a` | selection, rules, borders |
| `dim` | `#2e6e47` | comments, inactive text |
| `muted` | `#3f9862` | secondary text |
| `fg` | `#5ad688` | body text |
| `bright` | `#7ff0a5` | keywords, emphasis |
| `pale` | `#a6eebf` | strings, "dirty" |
| `glow` | `#b8f7cb` | cursor, errors (shown inverted) |
| `white` | `#e3fdea` | the top of the scale |

All commands below run from the repo root:

```sh
cd ~/code/Github/neovim-config   # or wherever the repo lives
git pull
```

---

## 1. Font

Ghostty can't load fonts from a folder in the repo the way WezTerm does on Windows, so OpenMono Nerd has to be installed.

```sh
cd /tmp
curl -LO https://github.com/anomalyco/openmono/releases/download/v1.002/OpenMonoNerd-1.002.zip
unzip -o OpenMonoNerd-1.002.zip -d OpenMonoNerd
cp OpenMonoNerd/OpenMonoNerd-1.002/ttf/*.ttf ~/Library/Fonts/
ls ~/Library/Fonts | grep OpenMonoNerd    # expect 8 files: Regular, Medium, SemiBold, Bold + italics
cd -
```

(A newer release may exist at https://github.com/anomalyco/openmono/releases/latest. Any `OpenMonoNerd-*.zip` works.)

Use the **Nerd** build, not plain `OpenMono`. Plain OpenMono draws arrows, the ellipsis and about 340 other symbols two cells wide, which breaks alignment in a terminal. It also lacks the icons. The family name to use in configs is `OpenMono Nerd`.

**Kinky (what Windows uses).** WezTerm on Windows draws letters in **OpenMono Kinky** (a looped `k`, long-tailed `f`, hooked `i`/`l`, curved `y`/`q`, slashed `0`) and takes icons from OpenMono Nerd. To match, install Kinky too:

```sh
cd /tmp
curl -LO https://github.com/anomalyco/openmono/releases/download/v1.002/OpenMonoKinky-1.002.zip
unzip -o OpenMonoKinky-1.002.zip -d OpenMonoKinky
cp OpenMonoKinky/OpenMonoKinky-1.002/ttf/OpenMonoKinky-{Regular,Bold,Italic,BoldItalic}.ttf ~/Library/Fonts/
cd -
```

(The zip has 90 styles. Those four are all a terminal needs. Copy the whole `ttf/` folder if you want every weight and width.)

---

## 2. Neovim

`win/nvim` and `mac/nvim` were identical for every file the theme touches, so most of this is copying.

```sh
mkdir -p mac/nvim/colors
cp win/nvim/colors/phosphor.lua              mac/nvim/colors/
cp win/nvim/lua/shubu/phosphor.lua           mac/nvim/lua/shubu/
cp win/nvim/lua/shubu/lazy.lua               mac/nvim/lua/shubu/
cp win/nvim/lua/shubu/plugins/lualine.lua    mac/nvim/lua/shubu/plugins/
cp win/nvim/lua/shubu/plugins/bufferline.lua mac/nvim/lua/shubu/plugins/
cp win/nvim/lua/shubu/plugins/floaterm.lua   mac/nvim/lua/shubu/plugins/
cp win/nvim/lua/shubu/plugins/greet.lua      mac/nvim/lua/shubu/plugins/
git rm mac/nvim/lua/shubu/plugins/colorscheme.lua   # Catppuccin, replaced by colors/phosphor.lua
```

What each one is:
- `colors/phosphor.lua` is the colour scheme. `lua/shubu/phosphor.lua` is the palette it, lualine, bufferline and floaterm all read.
- `lazy.lua` now ends with `vim.cmd.colorscheme("phosphor")`.
- `greet.lua` is the new start screen: the slanted "NeoVim" logo with a drop shadow, in greens. The Mac's old header (block-letter NEOVIM) becomes its narrow-window fallback, and the menu is the same as before.

**Don't copy `plugins/init.lua`.** The Mac version also loads vim-tmux-navigator. Add just this one entry to `mac/nvim/lua/shubu/plugins/init.lua`, right after the `"nvim-lua/plenary.nvim"` line:

```lua
  -- Monochrome icons: every icon takes DevIconDefault (colors/phosphor.lua)
  -- instead of its filetype's brand colour, which would be the only non-green
  -- thing on screen.
  { "nvim-tree/nvim-web-devicons", opts = { color_icons = false } },
```

Leave `smear-cursor.lua` alone. It's disabled on the Mac (Ghostty's cursor shader does that job).

Then open `nvim` and run `:Lazy clean` to delete the Catppuccin plugin.

---

## 3. Ghostty

### 3a. Theme file

Create **`mac/ghostty/themes/phosphor`** (no extension). Ghostty looks in `~/.config/ghostty/themes/` before its built-in themes, and `~/.config/ghostty` is a symlink to `mac/ghostty`, so this is found by name.

```ini
# Phosphor: green on soft black, after a monochrome CRT. Ghostty port of the
# "Phosphor" scheme in win/wezterm/wezterm.lua - same hexes, slot for slot.

background = #070a08
foreground = #5ad688

cursor-color = #b8f7cb
cursor-text = #070a08

selection-background = #16402a
selection-foreground = #e3fdea

# The 16 ANSI slots stay inside the hue, so git, eza and fastfetch output reads
# as part of the same screen. Red and yellow land on the palest greens: tools
# reach for them when they want attention, and pale is what stands out here.
palette = 0=#0e2d1c
palette = 1=#b8f7cb
palette = 2=#5ad688
palette = 3=#a6eebf
palette = 4=#45b571
palette = 5=#6fe39a
palette = 6=#94f2b8
palette = 7=#8fd6a6
palette = 8=#2e6e47
palette = 9=#e3fdea
palette = 10=#7ff0a5
palette = 11=#b8f7cb
palette = 12=#5ad688
palette = 13=#a6eebf
palette = 14=#b8f7cb
palette = 15=#e3fdea
```

### 3b. `mac/ghostty/modules/appearance.config`

Change three lines:

```diff
-theme = Catppuccin Mocha
+theme = phosphor

-cursor-color = #f9e2af
+cursor-color = #b8f7cb

-font-family = "Maple Mono NF"
+font-family = "OpenMono Nerd"
```

`cursor-color` is set here as well as in the theme because this line overrides the theme.

**To match Windows' Kinky letters**, list both fonts instead. Ghostty treats repeated `font-family` lines as a fallback chain, so Kinky draws the letters and OpenMono Nerd fills in the icons Kinky doesn't have:

```ini
font-family = "OpenMono Kinky"
font-family = "OpenMono Nerd"
```

One catch: like plain OpenMono, Kinky draws arrows and `…` two cells wide, and since it has those characters it wins over the fallback. Letters and code are unaffected. If a TUI ever misaligns on an arrow, swap the two lines.

OpenMono is a narrow face (an Iosevka build), so it looks smaller than Maple Mono at the same size. If 16 feels small, try `font-size = 17`.

In `mac/ghostty/config`, the comment next to `config-file = ?modules/matugen-colors.config` says "using the Catppuccin theme". Change it to Phosphor. If a `modules/matugen-colors.config` actually exists on the Mac, it overrides the theme, so delete or rename it.

Reload: **Cmd+Shift+,** (or restart Ghostty).

---

## 4. tmux

### 4a. Drop the Catppuccin plugin. `mac/tmux/conf/plugins.conf`

Delete the plugin line and its comment:

```diff
-# Catppuccin theme for tmux.
-#
-# Modern UI matching Neovim, Ghostty, etc.
-set -g @plugin 'catppuccin/tmux'
```

and the flavour block further down:

```diff
-# ------------------------------------------------------
-# Catppuccin
-# ------------------------------------------------------
-
-# Theme flavor
-set -g @catppuccin_flavor 'mocha'
```

TPM only loads plugins listed in this file, so the copy left in `plugins/` is ignored. The plugin has to go. Otherwise it still colours the message bar, copy-mode selection and so on in purple, because `status.conf` doesn't override those.

### 4b. Status bar. `mac/tmux/conf/status.conf`

The bar becomes the same flat text as the WezTerm tab bar:

```
 main │ ▎ 1 neovim-config    2 stylua              neovim-config ·  main
 ^session ^active: raised panel,  ^inactive:       ^cwd             ^branch
           bright marker           dim, no fill
```

**Replace everything from the top of the file down to (not including) the `# CPU / RAM / Network (Disabled)` header** with:

```tmux
# ╭─────────────────────────────────────────────────────╮
# │                    Status Bar                       │
# ╰─────────────────────────────────────────────────────╯
#
# A port of the WezTerm tab bar in win/wezterm/wezterm.lua,
# so both machines show the same bar - flat text in the
# Phosphor palette, styled like the footer of a log viewer:
# no fills, no arrows, text that gets brighter the more it
# matters.
#
#    main │ ▎ 1 neovim-config    2 stylua      neovim-config ·  main
#
# Change one, port to the other by hand.


# ------------------------------------------------------
# Status Bar Position
# ------------------------------------------------------

set -g status-position top
set -g status-justify left


# ------------------------------------------------------
# Palette
# ------------------------------------------------------
#
# Phosphor: same hexes as the `phosphor` table in
# wezterm.lua and nvim/lua/shubu/phosphor.lua.
#
set -g @bg     '#070a08'
set -g @bg1    '#082014'
set -g @bg2    '#0e2d1c'
set -g @bg3    '#16402a'
set -g @dim    '#2e6e47'
set -g @muted  '#3f9862'
set -g @fg     '#5ad688'
set -g @bright '#7ff0a5'
set -g @glow   '#b8f7cb'

# The bar itself: the terminal's own background, so it
# blends into the window instead of sitting on top of it.
set -g status-style 'bg=#070a08,fg=#5ad688'


# ------------------------------------------------------
# Glyphs
# ------------------------------------------------------
#
# \u escapes survive editors that mangle Nerd Font
# private-use codepoints. Double quotes are required.
#
set -g @marker      "▎"
set -g @icon_zoom   "\U000f004c"

# What a tab is called: the name you gave it with
# Prefix + , if you did, otherwise the cwd leaf.
set -g @tab_label '#{=24:#{?automatic-rename,#{b:pane_current_path},#W}}#{?window_zoomed_flag, #{@icon_zoom},}'


# ------------------------------------------------------
# Left Status Section
# ------------------------------------------------------

# Session name, then a thin rule before the tabs.
set -g status-left '#[fg=#{@muted}] #S #[fg=#{@bg3}]│ '
set -g status-left-length 30


# ------------------------------------------------------
# Window (Tab) List
# ------------------------------------------------------
#
# Inactive: no fill, number quieter than the title, the
# marker drawn in the background colour so every tab is
# the same width. Active: a faintly raised panel, a bright
# marker on its left edge, bright text. The trailing two
# spaces are the gap between tabs. No bold: a bar that
# shouts reads as an alarm on a monochrome screen.
#
set -g window-status-separator ''
set -g window-status-style 'default'
set -g window-status-current-style 'default'

set -g window-status-format \
'#[bg=#{@bg},fg=#{@bg}]#{@marker}#[fg=#{@bg3}] #I #[fg=#{@dim}]#{E:@tab_label}  '

set -g window-status-current-format \
'#[bg=#{@bg1},fg=#{@glow}]#{@marker} #I #[fg=#{@bright}]#{E:@tab_label}  #[bg=#{@bg}]'


# ------------------------------------------------------
# Right Status Section
# ------------------------------------------------------
#
# Folder, then branch (drawn by status-git.sh, which prints
# nothing outside a repo). #() runs async and is cached.
#
set -g status-right-length 80
set -g status-interval 5

set -g status-right \
'#[fg=#{@muted}]#{b:pane_current_path} #(~/.config/tmux/scripts/status-git.sh "#{pane_current_path}") '


# ------------------------------------------------------
# Messages, Selection, Popups
# ------------------------------------------------------
#
# The rest of tmux's chrome. catppuccin/tmux used to set
# these; without it they'd fall back to tmux's defaults.
#   message-style: `display` messages and the command prompt
#   mode-style:    copy-mode selection (same as Visual in nvim)
#
set -g message-style 'bg=#0e2d1c,fg=#b8f7cb'
set -g mode-style 'bg=#16402a,fg=#e3fdea'
set -g popup-border-style 'fg=#2e6e47'
set -g clock-mode-colour '#5ad688'
set -g display-panes-colour '#2e6e47'
set -g display-panes-active-colour '#b8f7cb'


```

That drops the old `@tab_icon` and per-process icon variables and the arrow glyphs. Nothing else references them.

**Further down in the same file**, change the pane border colours:

```diff
-set -g pane-border-style 'fg=#313244'
-set -g pane-active-border-style 'fg=#45475a'
+set -g pane-border-style 'fg=#16402a'
+set -g pane-active-border-style 'fg=#2e6e47'
```

Optional: the disabled CPU/RAM/network colours (`@status_cpu_low` etc.) are still Catppuccin. If you ever turn that collector back on, use `#3f9862` / `#a6eebf` / `#e3fdea` for low / medium / high, and `#070a08`, `#5ad688`, `#0e2d1c`, `#7ff0a5`, `#b8f7cb` for net base / text / surface / down / up.

### 4c. `mac/tmux/scripts/status-git.sh`

Replace the last `printf` line (the one with the arrow and the `#313244` pill) with:

```sh
# Phosphor: the dot and icon in bg3 (as quiet as a rule), the branch in fg.
# \xee\x9c\xa5 is U+E725, the Nerd Font git-branch glyph wezterm.lua uses.
printf '#[fg=#16402a]\xc2\xb7 \xee\x9c\xa5 #[fg=#5ad688]%s' "$branch"
```

### 4d. `mac/tmux/scripts/pane-footer.sh`

The footer at the bottom of each pane. Replace the colour block:

```sh
# Phosphor: the focused pane gets the prompt bar's colours - fg path,
# bright branch, pale when dirty - the others fade to dim.
if [[ $2 == 1 ]]; then
  bg='#0e2d1c' path_fg='#5ad688' branch_fg='#7ff0a5' dirty_fg='#a6eebf' div_fg='#2e6e47'
else
  bg='#082014' path_fg='#2e6e47' branch_fg='#2e6e47' dirty_fg='#2e6e47' div_fg='#16402a'
fi
```

and in the branch line, use the new divider colour instead of the hardcoded one:

```diff
-  out+="#[fg=#6c7086]\xee\x82\xb1#[fg=$fg] $branch "
+  out+="#[fg=$div_fg]\xee\x82\xb1#[fg=$fg] $branch "
```

Check both scripts still parse: `bash -n mac/tmux/scripts/status-git.sh mac/tmux/scripts/pane-footer.sh`.

Reload: **Prefix + r** (the config binds it), or `tmux source ~/.config/tmux/tmux.conf`. If the old bar sticks around, `tmux kill-server` and start fresh.

---

## 5. Prompt

**oh-my-posh: nothing to do.** `.zshrc` already uses `win/powershell/prompt.omp.yaml`, which is Phosphor now. oh-my-posh caches the parsed config, so clear it once:

```sh
oh-my-posh cache clear && exec zsh
```

**p10k fallback** (only used when oh-my-posh isn't installed): the Catppuccin hexes in `mac/zsh/.p10k.zsh` appear only inside the "Match the Windows prompt" block at the end, so one `sed` swaps them all, role for role:

```sh
sed -i '' \
  -e 's/#45475a/#0e2d1c/g' \
  -e 's/#6c7086/#2e6e47/g' \
  -e 's/#89b4fa/#5ad688/g' \
  -e 's/#a6e3a1/#7ff0a5/g' \
  -e 's/#f9e2af/#a6eebf/g' \
  -e 's/#cba6f7/#94f2b8/g' \
  -e 's/#f38ba8/#b8f7cb/g' \
  mac/zsh/.p10k.zsh
```

| Old (Catppuccin) | New (Phosphor) | Role |
|---|---|---|
| `#45475a` surface1 | `#0e2d1c` bg2 | the bar |
| `#6c7086` overlay0 | `#2e6e47` dim | divider |
| `#89b4fa` blue | `#5ad688` fg | path |
| `#a6e3a1` green | `#7ff0a5` bright | clean branch, `❯` |
| `#f9e2af` yellow | `#a6eebf` pale | dirty branch |
| `#cba6f7` mauve | `#94f2b8` mint | behind remote |
| `#f38ba8` red | `#b8f7cb` glow | failure |

These match the `palette:` block in `prompt.omp.yaml` exactly. While you're in the file, update the block's comments that still say Catppuccin, blue, green, red and so on.

fastfetch needs nothing. It uses the terminal's named colours, which Ghostty now maps to greens.

---

## 6. Check and commit

Open a new Ghostty window, start tmux, open `nvim`, and check:

- [ ] Text is green on soft black, and bold and italic look like real faces (they're installed now)
- [ ] tmux bar: session name, `│`, the active tab on a faint panel with a bright `▎`, inactive tabs dim, `folder · branch` on the right
- [ ] Copy mode (`Prefix + [`, select): the selection is dark green, not tmux yellow
- [ ] nvim start screen shows the slanted NeoVim logo in greens; icons in nvim-tree are green, not coloured
- [ ] `git status` / `eza` output is all greens
- [ ] Nerd Font icons render (no boxes) in the bar, prompt and nvim

Then commit from the Mac:

```sh
git add mac
git commit -m "mac: Phosphor theme and OpenMono Nerd font"
git push
```

**Rollback**, at any point before committing: `git checkout -- mac && git clean -fd mac`, then reload Ghostty and tmux.
