# Mac: Miasma-Phosphor and the Windows layout

Windows moved from Phosphor (all green) to **Miasma-Phosphor**: the earthy colours of [xero/miasma.nvim](https://github.com/xero/miasma.nvim) over Phosphor's dark background. These steps bring the Mac to the same theme and the same layout:

- the nvim theme and its plugins (lualine, bufferline, floating terminal, start screen);
- Ghostty and Terminal.app colours, matching WezTerm;
- tmux's status bar recoloured, and **no footer bar under every pane**: splits are a plain line, as in WezTerm;
- **the same prompt as Windows** (path, branch glyph, branch, ❯) in every pane, inside tmux too;
- lazygit's theme (optional).

| Part | Effort | What changes |
|---|---|---|
| [1. Neovim](#1-neovim) | 2 min | copy 10 files from `win/nvim`, one `sed` |
| [2. Ghostty and Terminal](#2-ghostty) | 2 min | new theme file, cursor colour, Terminal profile |
| [3. tmux](#3-tmux) | 3 min | new `status.conf`, one `sed` |
| [4. Prompt](#4-prompt) | 2 min | shared oh-my-posh prompt or Powerlevel10k fallback |
| [5. lazygit (optional)](#5-lazygit-optional) | 1 min | link the Windows config |
| [6. Check and commit](#6-check-and-commit) | 3 min | |

The palette, for reference. These are the hexes used in every file below (source of truth: `win/nvim/lua/shubu/miasma.lua`):

| Role | Hex | Used for |
|---|---|---|
| `void` | `#040604` | darkest chrome |
| `bg` | `#070a08` | terminal background |
| `bg1` | `#082014` | raised panels, cursorline |
| `bg2` | `#0e2d1c` | the current tab, the prompt bar |
| `bg3` | `#16402a` | selection, rules |
| `comment` | `#6d6d6d` | inactive tabs, borders, split lines |
| `muted` | `#847a52` | receding text (attributes, punctuation, inactive panes) |
| `fg` | `#e1d2a1` | text |
| `string` | `#ccac88` | strings, "dirty" ✱ |
| `green` | `#679367` | keywords |
| `olive` | `#828d51` | functions, types |
| `orange` | `#c28456` | constants |
| `rust` | `#b36d43` | errors and removed lines only |
| `gold` | `#d1b36e` | "the current one": active tab, focused panel |
| `sage` | `#9bb89b` | the branch, the prompt's ❯, html tags |
| `glow` | `#ebd49d` | cursor, the top of the scale |

All commands run from the repo root:

```sh
cd ~/code/Github/neovim-config   # or wherever the repo lives
git pull
```

---

## 1. Neovim

Every file below is identical between `win/nvim` and `mac/nvim` except for this theme work, so they copy straight over. I checked each one against the Mac copy. **Don't copy** `smear-cursor.lua` (it's off on the Mac, where Ghostty's cursor shader does that job) or anything in `core/`.

```sh
cp win/nvim/colors/{phosphor,miasma-phosphor,miasma-phosphor-warm}.lua   mac/nvim/colors/
cp win/nvim/lua/shubu/{phosphor,miasma,lazy}.lua                         mac/nvim/lua/shubu/
cp win/nvim/lua/shubu/plugins/{bufferline,lualine,greet,floaterm}.lua    mac/nvim/lua/shubu/plugins/
```

One Mac-only line still reads the old palette: the default icon colour in `plugins/init.lua`.

```sh
sed -i '' 's/require("shubu.phosphor").muted/require("shubu.miasma").olive/' mac/nvim/lua/shubu/plugins/init.lua
grep -n 'shubu.miasma' mac/nvim/lua/shubu/plugins/init.lua    # expect 1 line
```

What changes:

- **Colours:** `miasma-phosphor` becomes the default colorscheme. `:colorscheme phosphor` still gives you the all-green one.
- **Statusline:** each mode gets its own colour on the mode block (normal olive, insert sage, visual gold, command orange, replace rust). It shows the relative path, and hides the encoding and line endings unless they're unusual.
- **Tab strip:** inactive tabs are grey. The current tab is raised, with a gold edge.
- **Floating terminal** (Ctrl+\\): lazygit-style rounded panels, with a gold border on the focused one, no fill, and a terminal list styled like the tab strip.
- **Start screen:** xero's original orange/khaki/green logo.

---

## 2. Ghostty

Create the theme file. It uses the same 16 colours as WezTerm's "Miasma Phosphor" scheme and nvim's terminal, so a shell looks the same everywhere:

```sh
cat > mac/ghostty/themes/miasma-phosphor <<'EOF'
# Miasma-Phosphor: xero/miasma.nvim's earthy colours over Phosphor's dark
# background. Ghostty port of the "Miasma Phosphor" scheme in
# win/wezterm/wezterm.lua - same hexes, slot for slot.

background = #070a08
foreground = #e1d2a1

cursor-color = #ebd49d
cursor-text = #070a08

selection-background = #16402a
selection-foreground = #ebd49d

# Red is rust (not miasma's dark brown) so `-` lines and errors read; yellow
# gold; cyan sage. Black is bg2 so it shows on the dark background.
palette = 0=#0e2d1c
palette = 1=#b36d43
palette = 2=#679367
palette = 3=#d1b36e
palette = 4=#828d51
palette = 5=#c28456
palette = 6=#9bb89b
palette = 7=#e1d2a1
palette = 8=#6d6d6d
palette = 9=#e0976a
palette = 10=#9bb89b
palette = 11=#ebd49d
palette = 12=#828d51
palette = 13=#c28456
palette = 14=#b5cbb5
palette = 15=#ebd49d
EOF
```

Point `appearance.config` at it and recolour the cursor:

```sh
sed -i '' -e 's/^theme = phosphor$/theme = miasma-phosphor/' \
          -e 's/^cursor-color = #b8f7cb$/cursor-color = #ebd49d/' \
          mac/ghostty/modules/appearance.config
grep -n '^theme\|^cursor-color' mac/ghostty/modules/appearance.config
# expect:  theme = miasma-phosphor   and   cursor-color = #ebd49d
```

The old `themes/phosphor` file stays, so you can switch back. Use **Ghostty → Reload Configuration** to apply the change.

For Terminal.app, import [Miasma-Phosphor.terminal](../mac/terminal/Miasma-Phosphor.terminal) in **Settings → Profiles** and select **Default**. Both terminals use OpenMono Nerd at 16 pt. See the [font installation instructions](mac-phosphor-theme.md#1-font).

---

## 3. tmux

Two changes, both in `mac/tmux/conf/status.conf`:

1. **Recolour** the bar to match WezTerm's tab bar: grey tabs; the current tab raised to bg2 with a gold `▎` marker; the folder in grey and the branch in sage on the right.
2. **Drop the pane footers.** Right now every pane has a path/branch bar along its bottom. Windows has nothing there: splits are a plain grey line and the prompt shows the path. With the footer gone, the prompt shows the path inside tmux too (part 4).

Replace the whole file:

```sh
cat > mac/tmux/conf/status.conf <<'EOF'
# ╭─────────────────────────────────────────────────────╮
# │                    Status Bar                       │
# ╰─────────────────────────────────────────────────────╯
#
# A port of the WezTerm tab bar in win/wezterm/wezterm.lua,
# so both machines show the same bar - flat text in the
# Miasma-Phosphor palette: grey tabs, the current one
# raised with a gold marker, folder and branch on the right.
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
# Miasma-Phosphor: same hexes as the `miasma` table in
# wezterm.lua and win/nvim/lua/shubu/miasma.lua.
#
set -g @bg      '#070a08'
set -g @bg1     '#082014'
set -g @bg2     '#0e2d1c'
set -g @bg3     '#16402a'
set -g @comment '#6d6d6d'
set -g @muted   '#847a52'
set -g @fg      '#e1d2a1'
set -g @gold    '#d1b36e'
set -g @sage    '#9bb89b'
set -g @glow    '#ebd49d'

# The bar itself: the terminal's own background, so it
# blends into the window instead of sitting on top of it.
set -g status-style 'bg=#070a08,fg=#e1d2a1'

# Inactive panes fade to muted khaki, as WezTerm dims them
# (inactive_pane_hsb in wezterm.lua).
set -g window-style 'fg=#847a52'
set -g window-active-style 'fg=default'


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
set -g status-left '#[fg=#{@comment}] #S #[fg=#{@bg3}]│ '
set -g status-left-length 30


# ------------------------------------------------------
# Window (Tab) List
# ------------------------------------------------------
#
# Inactive: no fill, number quieter than the title, the
# marker drawn in the background colour so every tab is
# the same width. Active: raised to bg2, a gold marker and
# number, the title in text khaki - the same marks as the
# current tab in nvim's tab strip. The trailing two spaces
# are the gap between tabs.
#
set -g window-status-separator ''
set -g window-status-style 'default'
set -g window-status-current-style 'default'

set -g window-status-format \
'#[bg=#{@bg},fg=#{@bg}]#{@marker}#[fg=#{@bg3}] #I #[fg=#{@comment}]#{E:@tab_label}  '

set -g window-status-current-format \
'#[bg=#{@bg2},fg=#{@gold}]#{@marker} #I #[fg=#{@fg}]#{E:@tab_label}  #[bg=#{@bg}]'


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
'#[fg=#{@comment}]#{b:pane_current_path} #(~/.config/tmux/scripts/status-git.sh "#{pane_current_path}") '


# ------------------------------------------------------
# Messages, Selection, Popups
# ------------------------------------------------------
#
#   message-style: `display` messages and the command prompt
#   mode-style:    copy-mode selection (same as Visual in nvim)
#
set -g message-style 'bg=#0e2d1c,fg=#ebd49d'
set -g mode-style 'bg=#16402a,fg=#ebd49d'
set -g popup-border-style 'fg=#6d6d6d'
set -g clock-mode-colour '#e1d2a1'
set -g display-panes-colour '#6d6d6d'
set -g display-panes-active-colour '#d1b36e'


# ------------------------------------------------------
# CPU / RAM / Network (Disabled)
# ------------------------------------------------------
#
# The bar used to show these on the right. To bring them
# back, uncomment the collector and append to status-right:
#
#   set -ag status-right "#[fg=#{@status_cpu_color}] 󰻠 #{@status_cpu} #[fg=#{@status_ram_color}] 󰍛 #{@status_ram} #{@status_net}"
#
set -g @status_cpu_low '#847a52'
set -g @status_cpu_medium '#ccac88'
set -g @status_cpu_high '#b36d43'
set -g @status_ram_low '#847a52'
set -g @status_ram_medium '#ccac88'
set -g @status_ram_high '#b36d43'
set -g @status_net_base '#070a08'
set -g @status_net_text '#e1d2a1'
set -g @status_net_surface '#0e2d1c'
set -g @status_net_down '#9bb89b'
set -g @status_net_up '#ebd49d'
set -g @status_net_threshold '30720'

# run-shell -b "~/.config/tmux/scripts/status-feed.sh 5"


# ------------------------------------------------------
# Pane Borders
# ------------------------------------------------------
#
# No footer bar under each pane: splits are a plain grey
# line, as in WezTerm, and the prompt shows where you are
# (it is the same oh-my-posh bar inside tmux as outside).
#
set -g pane-border-status off
set -g pane-border-style 'fg=#6d6d6d'
set -g pane-active-border-style 'fg=#6d6d6d'
EOF
```

The branch on the right of the bar is drawn by `status-git.sh`. Make it sage, as in WezTerm:

```sh
sed -i '' 's/#\[fg=#5ad688\]%s/#[fg=#9bb89b]%s/' mac/tmux/scripts/status-git.sh
grep -c '9bb89b' mac/tmux/scripts/status-git.sh    # expect 1
```

`scripts/pane-footer.sh` isn't used any more. Leave it or `git rm` it, as you prefer.

Reload tmux (restarting Ghostty isn't enough):

```sh
tmux source ~/.config/tmux/tmux.conf
```

---

## 4. Prompt

**No edit needed.** `mac/zsh/.zshrc` already uses oh-my-posh with **the same theme file as Windows** (`win/powershell/prompt.omp.yaml`), and that file already has the new colours and the branch glyph in place of the old arrow:

```
 ~/../neovim-config/win/wezterm   main ✱  ❯
```

The **Powerlevel10k fallback** in `mac/zsh/.p10k.zsh` also shows the path, branch and exit status inside tmux. To use the shared oh-my-posh config, install the prompt engine:

```sh
brew install jandedobbeleer/oh-my-posh/oh-my-posh
exec zsh
```

If the prompt still looks like p10k, check the two things `.zshrc` needs:

```sh
command -v oh-my-posh          # must print a path
ls -l ~/.zshrc                 # must be a symlink into this repo (mac/zsh/.zshrc);
                               # a plain copy can't find win/powershell/prompt.omp.yaml
```

oh-my-posh caches the parsed theme. After a `git pull` that changes the prompt, run `oh-my-posh cache clear` and then `exec zsh`.

The nvim floating terminal on the Mac runs zsh, so it shows this prompt as well.

---

## 5. lazygit (optional)

Windows themes lazygit from `win/lazygit/config.yml`: rounded panels, a gold border on the focused one, the selected line on bg2. Nothing in the file is Windows-specific, so the Mac can use it directly:

```sh
dir="$(lazygit --print-config-dir)"           # ~/Library/Application Support/lazygit by default
mkdir -p "$dir"
[ -f "$dir/config.yml" ] && mv "$dir/config.yml" "$dir/config.yml.bak"   # keep any old one
ln -s "$PWD/win/lazygit/config.yml" "$dir/config.yml"
```

The added and removed lines in lazygit's diff take their colour from the terminal: rust and green, from the Ghostty theme in part 2.

---

## 6. Check and commit

1. **Ghostty:** select **Ghostty → Reload Configuration**. The background stays dark, the text is khaki, and the cursor is a pale gold block.
2. **tmux:** the current tab has a gold `▎` and a raised background. Split a pane (`Ctrl+Alt+\`): you get a thin grey line between the panes and **no bar along the bottom**.
3. **Prompt:** in a tmux pane you see the full bar: path, branch glyph, branch, ❯. Run `false`, and the ❯ turns rust and `✘ 1` appears.
4. **Neovim:** open any file:
   - the mode block is olive, and turns sage in insert mode;
   - function names are gold and bold, keywords green, strings tan;
   - `Ctrl+\` opens the floating terminal with rounded borders;
   - `:colorscheme` prints `miasma-phosphor`.
5. **lazygit** (if you did part 5): `<leader>gg` in nvim. The focused panel has a gold border, and `-` lines are rust.

Commit:

```sh
git add mac/nvim mac/ghostty mac/tmux
git commit -m "mac: Miasma-Phosphor theme, Windows layout (no pane footers)"
```
