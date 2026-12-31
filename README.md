# dotfiles

Two machines, two stacks. They used to share WezTerm + Neovim. They don't anymore:

- **Mac (personal):** Ghostty (shaders) + tmux + zsh + Neovim — this is the setup I'm learning on.
- **Windows (work):** WezTerm + PowerShell + Neovim. Day-to-day editor is VS Code; nvim is for terminal work.

```
mac/   nvim, ghostty, terminal, tmux, zsh, fastfetch
win/   nvim, wezterm, powershell, lazygit, fastfetch
docs/  Neovim keymap/plugin reference (Mac nvim, Windows differences noted),
       Windows day-to-day workflow, Claude Code notes
```

Each platform has its own Neovim config. Update shared mappings in both trees. On Mac, `Space e o` reveals the current file in Finder. On Windows it opens File Explorer.

## Mac

| Folder | Configures | Symlink to |
|---|---|---|
| [`mac/nvim/`](mac/nvim/) | Neovim | `~/.config/nvim` |
| [`mac/ghostty/`](mac/ghostty/) | Ghostty + GLSL shaders | `~/.config/ghostty` |
| [`win/lazygit/config.yml`](win/lazygit/config.yml) | Shared LazyGit theme | `~/Library/Application Support/lazygit/config.yml` |
| [`mac/tmux/`](mac/tmux/) | tmux (TPM plugins stay untracked) | `~/.config/tmux` |
| [`mac/zsh/`](mac/zsh/) | zsh (oh-my-zsh + oh-my-posh, p10k fallback) | `~/.zshrc`, `~/.p10k.zsh` |
| [`mac/fastfetch/`](mac/fastfetch/) | fastfetch | `~/.config/fastfetch` |

Mac shell is zsh. Windows shell is PowerShell. They are separate files — the PowerShell profile only *imitates* a few zsh habits (eza, zoxide, history search).

```sh
brew install neovim ghostty tmux fastfetch eza zoxide fzf fd ripgrep lazygit chafa \
             zsh-autosuggestions zsh-syntax-highlighting jandedobbeleer/oh-my-posh/oh-my-posh
# oh-my-posh draws the prompt from win/powershell/prompt.omp.yaml, the same
# file Windows uses. Without it, .zshrc falls back to powerlevel10k.
# oh-my-zsh + powerlevel10k still install separately:
#   sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
#   git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
#     ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k

git clone https://github.com/Shubham-yelekar/neovim-config.git ~/dotfiles
cd ~/dotfiles

# back up anything already at these paths first
ln -sfn "$PWD/mac/nvim"      ~/.config/nvim
ln -sfn "$PWD/mac/ghostty"   ~/.config/ghostty
mkdir -p "$(lazygit -cd)"
ln -sfn "$PWD/win/lazygit/config.yml" "$(lazygit -cd)/config.yml"
ln -sfn "$PWD/mac/tmux"      ~/.config/tmux
ln -sfn "$PWD/mac/fastfetch" ~/.config/fastfetch
ln -sfn "$PWD/mac/zsh/.zshrc"   ~/.zshrc
ln -sfn "$PWD/mac/zsh/.p10k.zsh" ~/.p10k.zsh

# TPM — once, then Prefix+I inside tmux
git clone --depth=1 --single-branch --no-tags \
  https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm
```

The tmux status bar highlights the active tab and shows the current folder and Git branch. Inactive panes use a dimmer default foreground. Applications that set explicit text colors keep those colors.

Ghostty and Terminal.app use **OpenMono Nerd** at 16 pt. See the [Miasma-Phosphor guide](docs/mac-miasma-phosphor.md) for the palette and layout. To use the [Terminal profile](mac/terminal/Miasma-Phosphor.terminal), import it under **Settings → Profiles** and select **Default**.

Ghostty starts a login shell in `~/Developer`. The repo enables cursor smear, bloom, BetterCRT, modified-retro and TFT in that order. For a separate local copy, check `~/.config/ghostty/modules/shaders.config` for the active list. Use **Ghostty → Reload Configuration** after editing a shader.

**Mac shortcuts**

| Keys or command | Action |
|---|---|
| `r` / `Ctrl+G` | Pick a Git repo under `~/Developer` with fzf |
| `s` | Pick a recent folder from zoxide |
| `rv` / `sv` | Pick a repo or recent folder and open Neovim there |
| `v [path]` | Open a path or the current directory in Neovim |
| `ll` / `la` | Long listing with Git status. `la` includes hidden files |
| `lt` / `ff` | Two-level directory tree / Fastfetch |
| `Ctrl+S` / `Ctrl+A` | Save / copy the entire buffer in Neovim |
| `Shift+arrows` | Select text in Neovim |
| `Space e o` / `:Reveal` | Show the current file or selected tree node in Finder |
| `Space g g` / `:LazyGit` | Open Lazygit in a floating Neovim terminal |
| `Ctrl+click` | Open a URL or jump to `file:line` in Neovim. Relative paths use the clicked pane’s directory |
| `Ctrl+Alt+V` | Enter tmux copy mode |
| `Ctrl+Cmd+arrows` / `Ctrl+Option+arrows` | Resize by 3 cells in Ghostty. In Neovim Normal mode, a split on that axis takes priority |
| `Ctrl+Alt+B` | Maximize a Neovim split or zoom a shell pane |

Pass a search query after `r`, `rv`, `s` or `sv` to filter the picker. Use `builtin r` for zsh’s original history command.

**Editing from Lazygit**

Select a file in the Files panel. With the default Mac settings and no editor override, `e` launches Vim in the terminal, even when you started Lazygit with `Space g g`. Use `o` to open the file in its default macOS app. To edit it in the current Neovim session, press `q` and use `Space Space` to find the file.

For a separate Neovim editor, set the following in `~/Library/Application Support/lazygit/config.yml`. Run `lazygit -cd` to check the config directory.

```yaml
os:
  editPreset: nvim
```

**Mac reference** [Neovim, Lazygit, tmux and zsh](docs/index.html)

🤖 **Claude Code on this Mac** — install, billing, limits, commands: [`docs/claude-code-mac.md`](docs/claude-code-mac.md)

## Windows

Work machine: VS Code for editing, nvim + WezTerm + PowerShell for terminal work.

| Folder | Configures | Link to |
|---|---|---|
| [`win/nvim/`](win/nvim/) | Neovim | `%LOCALAPPDATA%\nvim\` (**not** `~\.config\nvim` — nvim ignores that on Windows) |
| [`win/wezterm/`](win/wezterm/) | WezTerm | `~\.config\wezterm\` |
| [`win/powershell/`](win/powershell/) | PowerShell profile | `~\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1` |
| [`win/fastfetch/`](win/fastfetch/) | fastfetch | `~\.config\fastfetch\` |

```powershell
winget install Neovim.Neovim wez.wezterm Fastfetch-cli.Fastfetch `
               eza-community.eza ajeetdsouza.zoxide junegunn.fzf `
               sharkdp.fd BurntSushi.ripgrep.MSVC JesseDuffield.lazygit `
               JanDeDobbeleer.OhMyPosh

git clone https://github.com/Shubham-yelekar/neovim-config.git E:\dotfiles
cd E:\dotfiles
# Directory junctions need no elevation. Back up anything already at these paths first.
New-Item -ItemType Junction -Path "$env:LOCALAPPDATA\nvim"            -Target "$PWD\win\nvim"
New-Item -ItemType Junction -Path "$env:USERPROFILE\.config\wezterm"  -Target "$PWD\win\wezterm"
New-Item -ItemType Junction -Path "$env:USERPROFILE\.config\fastfetch" -Target "$PWD\win\fastfetch"

# The profile is a file, and file symlinks need an elevated shell or Developer Mode.
# A stub that dot-sources the repo copy works everywhere and behaves the same:
New-Item -ItemType Directory -Force "$env:USERPROFILE\Documents\WindowsPowerShell" | Out-Null
". `"$PWD\win\powershell\Microsoft.PowerShell_profile.ps1`"" |
  Set-Content "$env:USERPROFILE\Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1" -Encoding utf8
```

nvim's floating terminal (`Ctrl+\`) runs **Git Bash**, so Git for Windows must be installed (`winget install Git.Git`). `win/nvim/lua/shubu/core/options.lua` looks for it under `Program Files`, `Program Files (x86)` and `%LOCALAPPDATA%\Programs\Git`; if none exist, nvim keeps cmd.exe.

WezTerm loads the bundled OpenMono Kinky (with OpenMono Nerd as the fallback for icons) from `win/wezterm/font/` and starts PowerShell so the profile (oh-my-posh, zoxide, eza, fzf pickers) actually runs.

Both platforms use **Miasma-Phosphor**. The foreground palette lives in `win/nvim/lua/shubu/miasma.lua`, the `miasma` table in `win/wezterm/wezterm.lua` and the `palette` block in `win/powershell/prompt.omp.yaml`.

Since there is no tmux here, WezTerm's own panes take its place on the same `Ctrl+Alt+*` chords the Mac uses: `\` and `-` split, `w` closes, `hjkl` moves, the arrows resize, `b` zooms, `v` enters copy mode. `Ctrl+Alt+hjkl`, the arrows and `b` check whether Neovim is the pane's foreground process and forward the key to it if so — the WezTerm-side equivalent of `mac/tmux/scripts/pane-nav.sh`.

📖 **Day-to-day on this PC** — WezTerm tabs, the shell pickers, nvim keys, the floating terminal, Claude Code sessions: [`docs/windows-workflow.md`](docs/windows-workflow.md)

## Notes

- **Do not share one WezTerm config across both machines anymore.** Mac is Ghostty; Windows is WezTerm.
- **Do not share a shell config.** `mac/zsh/` is zsh; `win/powershell/` is a separate PowerShell port.
- **Blur is Windows-only in `win/wezterm`.** `win32_system_backdrop = "Acrylic"` needs `window_background_opacity` low enough for the backdrop to show. `macos_window_background_blur` in that file is leftover and unused on Windows.
- **fastfetch's chafa logo** is flaky on the winget build; same config draws the image on macOS.
- `mac/nvim/lazy-lock.json` and `win/nvim/lazy-lock.json` pin Neovim plugins per machine. Commit after `:Lazy update`.
- **Pane keys are `Ctrl+Alt+*` on both machines**, driving tmux on the Mac and WezTerm panes on Windows. Both decide per keypress whether the chord belongs to Neovim by looking at the pane's foreground process, not at a flag the editor set — a killed nvim cannot strand the keys that way.
- **Terminal in nvim is floaterm on both machines** (toggleterm is gone). `Ctrl+\` toggles it, `Esc Esc` leaves terminal mode, and `Ctrl+h` opens its terminal list. On Mac, vim-tmux-navigator's default maps are off because its `Ctrl+\` took over the toggle. "Previous pane" is now `<leader>\` (plain `<C-w>p` on Windows).
- tmux plugins live in `~/.config/tmux/plugins/` and are gitignored. Reinstall with TPM on a new Mac.
