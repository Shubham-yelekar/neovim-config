# dotfiles

Two machines, two stacks. They used to share WezTerm + Neovim. They don't anymore:

- **Mac (personal):** Ghostty (shaders) + tmux + zsh + Neovim — this is the setup I'm learning on.
- **Windows (work):** WezTerm + PowerShell + Neovim. Day-to-day editor is VS Code; nvim is for terminal work.

```
mac/   nvim, ghostty, tmux, zsh, fastfetch
win/   nvim, wezterm, powershell, fastfetch
docs/  Neovim keymap/plugin reference (Mac nvim, Windows differences noted),
       Windows day-to-day workflow, Claude Code notes
```

The two `nvim/` trees are deliberate copies, not a shared config. Same keymaps and plugins; `win/nvim` drops vim-tmux-navigator, keeps smear-cursor on, sets the shell to Git Bash for floaterm, and adds reveal-in-Explorer. The `Ctrl+Alt+hjkl` chords are on both — forwarded by tmux on the Mac, by WezTerm on Windows. Change one, port to the other by hand.

## Mac

| Folder | Configures | Symlink to |
|---|---|---|
| [`mac/nvim/`](mac/nvim/) | Neovim | `~/.config/nvim` |
| [`mac/ghostty/`](mac/ghostty/) | Ghostty + GLSL shaders | `~/.config/ghostty` |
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
ln -sfn "$PWD/mac/tmux"      ~/.config/tmux
ln -sfn "$PWD/mac/fastfetch" ~/.config/fastfetch
ln -sfn "$PWD/mac/zsh/.zshrc"   ~/.zshrc
ln -sfn "$PWD/mac/zsh/.p10k.zsh" ~/.p10k.zsh

# TPM — once, then Prefix+I inside tmux
git clone --depth=1 --single-branch --no-tags \
  https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm
```

The tmux status bar (`mac/tmux/conf/status.conf`) is a port of the WezTerm tab bar: same index pill + cwd tabs on the left, folder + git branch on the right.

Need a Nerd Font. Ghostty is set to `Maple Mono NF`; install that (or change `mac/ghostty/modules/appearance.config`).

Windows has moved to the Phosphor theme and OpenMono Nerd; the Mac hasn't yet. [`docs/mac-phosphor-theme.md`](docs/mac-phosphor-theme.md) is the step-by-step guide to bring it over.

Ghostty launches `mac/ghostty/scripts/launch.sh`, which starts a login shell in `~/Developer` and lets tmux own tabs/panes. Cursor-smear, bloom and modified-retro shaders are on; others are commented in `mac/ghostty/modules/shaders.config`.

📖 **nvim + tmux reference:** [`docs/index.html`](docs/index.html)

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

Everything is drawn in **Phosphor**, a green-on-near-black palette. Its hexes live in `win/nvim/lua/shubu/phosphor.lua` (nvim), the `phosphor` table in `win/wezterm/wezterm.lua`, and the `palette` block in `win/powershell/prompt.omp.yaml` plus the PSReadLine colours in the profile; change one, change all.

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
