# Windows — fresh install checklist

Rebuilding this setup after a Windows reformat: WezTerm, PowerShell, Neovim and VS Code.
Install things in the order below. Each step needs something from the step before it.

---

## 0. Before you format (do this on the old install)

If you reformat only `C:`, then `E:\shubham-git`, this repo and `E:\main-repos` stay as they are. Nothing below lives in the repo, though, and all of it is on `C:`:

```powershell
$bk = "E:\pc-backup"; New-Item -ItemType Directory -Force $bk | Out-Null

winget export -o "$bk\winget.json"                       # every winget-known app, re-importable
code --list-extensions > "$bk\vscode-extensions.txt"     # VS Code extensions
Copy-Item "$env:APPDATA\Code\User" "$bk\vscode-user" -Recurse   # settings.json, keybindings.json, snippets
Copy-Item "$env:USERPROFILE\.gitconfig" $bk
Copy-Item "$env:USERPROFILE\.ssh" "$bk\ssh" -Recurse     # keys — keep this backup private
Copy-Item (Get-PSReadLineOption).HistorySavePath $bk     # shell history (feeds the Up-arrow prefix search)
Copy-Item "$env:LOCALAPPDATA\zoxide\db.zo" $bk -ErrorAction SilentlyContinue   # cd frecency
Copy-Item "$env:USERPROFILE\.claude" "$bk\claude" -Recurse   # Claude Code settings + memory
where.exe cl gcc clang zig make 2>$null > "$bk\compilers.txt"  # which C compiler treesitter is using today

# .env files: API keys and DB URLs. git ignores them, so they exist ONLY on this disk.
# 12 of them across both repo roots. Copy them even if E: is not being formatted.
foreach ($root in 'E:\shubham-git','E:\main-repos') {
  Get-ChildItem $root -Recurse -Force -File -Include .env,.env.local -ErrorAction SilentlyContinue |
    Where-Object FullName -notmatch '\\node_modules\\' | ForEach-Object {
      $dest = Join-Path "$bk\env" ($_.FullName.Substring(3))   # keeps the repo path
      New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
      Copy-Item $_.FullName $dest
    }
}
```

VS Code Settings Sync (sign in with GitHub or Microsoft) can replace the `vscode-user` and extensions copies. Turn it on before you format.

`$bk\ssh` and `$bk\env` hold secrets. Keep them out of anything that syncs or gets pushed.

---

## 1. Base

| # | Install | Why | Command |
|---|---|---|---|
| 1 | **Git for Windows** | git, plus **Git Bash**: floaterm's shell (`options.lua` looks for it in `Program Files`) | `winget install Git.Git` |
| 2 | **PowerShell execution policy** | Windows 11 starts with `Restricted`, so the profile **won't load** until you change it | `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` |

Open a new terminal after this step so the new `PATH` is picked up.

## 2. Terminal + shell

| Install | Used by | winget id |
|---|---|---|
| WezTerm | the terminal (font is bundled in `win/wezterm/font/`, so you don't install one) | `wez.wezterm` |
| Oh My Posh | prompt (`prompt.omp.yaml`) | `JanDeDobbeleer.OhMyPosh` |
| zoxide | `cd`, `cdi`, `s`, `sv` | `ajeetdsouza.zoxide` |
| fzf | `r`, `rv`, `s`, `sv` pickers | `junegunn.fzf` |
| fd | repo scan in `r`/`rv`; Telescope find_files | `sharkdp.fd` |
| eza | `ls` `ll` `la` `lt` | `eza-community.eza` |
| fastfetch | `ff` (optional) | `Fastfetch-cli.Fastfetch` |

```powershell
winget install wez.wezterm JanDeDobbeleer.OhMyPosh ajeetdsouza.zoxide junegunn.fzf sharkdp.fd eza-community.eza Fastfetch-cli.Fastfetch
```

## 3. Node (nvm-windows)

Use **nvm-windows**. Don't also install Node from winget or nodejs.org: nvm owns `C:\Program Files\nodejs` (it's a symlink to the active version), and a second install fights it for that path.

### Versions — you need two

| Version | Role | Who needs it |
|---|---|---|
| **24 LTS** | default, every day | Next 15/16, Vite 5–8, React 18/19, Prisma 7 (needs ≥ 20.19), Angular 19, CRA (`react-scripts` 5), webpack 5, Express, Capacitor 5. Also Mason's npm-based servers. **Still ships corepack** (Node 25+ dropped it). |
| **14** | legacy only | The **five Angular 11 projects**: `mahindra-webrtc-configurator` (`.nvmrc` says 14.3.0), `honda_webrtc_2022/honda`, `maruti_brezza_2023`, `nissan-dealership-application`, `webrtc-configurator-uat-website`. Also `honda_webrtc_2022/new_Honda_Html` (`node-sass` 7, prebuilt binaries stop at Node 17) and `Flipbooks` (webpack 2 beta). Angular 11's webpack 4 breaks on Node 17+ with `ERR_OSSL_EVP_UNSUPPORTED`. |

The old install had 14.12, 20.15, 22.19, 24.12, 24.18 and 26.13. Leave out **20** (end-of-life since April 2026, and no project needs it), **22** (24 covers everything it ran), the duplicate **24.12**, and **26** (no project needs it, and it has no corepack). If Angular 19 (`pixel_website_template`) refuses Node 24 one day, `nvm install 22` takes a minute.

```powershell
winget install CoreyButler.NVMforWindows
# new terminal, then:
nvm install 24
nvm install 14
nvm use 24            # nvm use swaps a symlink in Program Files, so it shows a UAC prompt
corepack enable pnpm  # pnpm comes from each repo's packageManager field (ai-showroom pins pnpm@10.17.1)
```

nvm-windows does **not** read `.nvmrc`. Run `nvm use 14` before working on any of the Angular 11 repos, and `nvm use 24` after.

### Package managers

| Tool | Needed? | Why |
|---|---|---|
| npm | yes (bundled) | ~40 of the projects use `package-lock.json` |
| pnpm | yes, through **corepack** | `portfolio-v4`, `ai-showroom`, `ai-showroom-v2`, `artec-studio-frontend`, `artec_3d_ai`, `animation-in-web-course` |
| yarn | **no** | only `backend-fakeapi/fake-apis` has a `yarn.lock`, and it has a `package-lock.json` too |
| bun | no | nothing uses it |

### Global CLIs — install on Node 24 only

With nvm, global packages belong to **one** Node version. Switch with `nvm use 14` and they're gone until you switch back.

```powershell
npm i -g tree-sitter-cli vercel eas-cli
```

| Global | Keep? | Note |
|---|---|---|
| `tree-sitter-cli` | **yes** | Neovim's treesitter needs it. On the old PC it was installed under **Node 14**, so on Node 24 it was missing from PATH. |
| `vercel` | yes | Was installed three times: Node 22, Node 24.12 and pnpm global. Install it once. |
| `eas-cli` | if you still ship the Expo app (`nissan-tv-app`) | |
| `@angular/cli` | **no** | The global was 16, which matches neither of your Angular versions (11 and 19). Use each project's own: `npx ng serve`. |
| `typescript` | no | Every TS project has its own `tsc`. Use `npx tsc`. |
| `live-server`, `http-server` | no | Run `npx serve` (or Vite) when you need one. |
| `@sanity/cli`, `jsrepo` | no | `@sanity/cli` was a broken install, and `jsrepo` was a one-off. Run them with `npx` if you need them again. |
| `yarn`, `pnpm` as globals | no | corepack provides pnpm |
| `@anthropic-ai/*` (on old Node 24.12) | no | Claude Code uses the native installer (§6) |

**Don't recreate `%APPDATA%\npm`.** The old PATH included it: a leftover global folder from before nvm, which put a stale `ng` 16, `tsc` 5.8, yarn and pnpm ahead of whatever Node was active. Also leave out `%LOCALAPPDATA%\pnpm` (only `vercel` was there). Keep every global in nvm's per-version folders.

## 4. Neovim + what it calls

| Install | Used by | winget id |
|---|---|---|
| Neovim **0.12+** | editor (`htmlangular` filetype, treesitter `main` branch) | `Neovim.Neovim` |
| ripgrep | Telescope live grep, `<leader>fg` / `fw` | `BurntSushi.ripgrep.MSVC` |
| lazygit | `<leader>gg` | `JesseDuffield.lazygit` |
| Node 24 (§3) | **Mason**: ts_ls, angularls, html, cssls, tailwindcss, emmet_ls, pyright, prettier and eslint_d are all npm packages | — |
| tree-sitter CLI ≥ 0.25 (§3) | nvim-treesitter `main` compiles parsers with it | — |
| **C compiler** | tree-sitter CLI needs one to build parsers; without it you get no JS/TS/TSX/HTML/CSS highlighting | see below |
| Python 3.13 (§6) | `black` + `isort` in `formatting.lua`; Mason doesn't install those two | `py -m pip install black isort` |

```powershell
winget install Neovim.Neovim BurntSushi.ripgrep.MSVC JesseDuffield.lazygit
```

Open nvim **on Node 24**. Mason runs whatever `npm` is active, so starting it after `nvm use 14` installs the servers with the old Node.

**C compiler.** Use whatever `compilers.txt` from step 0 shows. MSVC is the known-good choice because tree-sitter finds it without a Developer prompt. It is also big (several GB):

```powershell
winget install Microsoft.VisualStudio.2022.BuildTools --override "--quiet --wait --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"
```

`tar` and `curl` ship with Windows 11. You don't need to install them.

`make` is **not** required. Telescope skips `telescope-fzf-native` when `make` is missing, and LuaSnip's `install_jsregexp` build step fails without it but nothing breaks.

## 5. VS Code

```powershell
winget install Microsoft.VisualStudioCode
```

Then do one of these:
- sign in to **Settings Sync**, or
- restore by hand: copy `E:\pc-backup\vscode-user\*` to `%APPDATA%\Code\User\`, then
  `Get-Content E:\pc-backup\vscode-extensions.txt | % { code --install-extension $_ }`

## 6. Other tools

| Install | Command |
|---|---|
| Claude Code | `irm https://claude.ai/install.ps1 \| iex`, then copy `E:\pc-backup\claude` back to `~\.claude` |
| GitHub CLI *(if you use it)* | `winget install GitHub.cli` |
| git identity + keys | copy `.gitconfig` and `ssh\` back to `%USERPROFILE%` |
| git long paths | `git config --global core.longpaths true`: deep `node_modules` trees go past Windows' 260-character limit |

### Python for Claude

Claude Code itself is a native binary. Several of its skills, though, run Python scripts on **this** machine, and Claude falls back to Python for one-off scripts when it's there. The old PC had **two** Pythons (3.11 at `C:\Python311` on PATH, plus 3.13 under the `py` launcher), and only `pypdf` and `openpyxl` were installed, so the document skills were half working. Install one Python instead:

```powershell
winget install Python.Python.3.13        # one Python; tick "Add to PATH" if the installer asks

# Claude's document skills: pdf, docx, xlsx, pptx (their scripts import these)
py -m pip install pypdf pdfplumber reportlab openpyxl defusedxml lxml

# watch-video plugin: needs Python ≥ 3.10, and its README installs these
py -m pip install --user faster-whisper yt-dlp Pillow imagehash pytesseract
winget install Gyan.FFmpeg UB-Mannheim.TesseractOCR

# Neovim formatters (optional, see formatting.lua)
py -m pip install black isort
```

- **Turn off the Store `python3` alias**: Settings → Apps → Advanced app settings → App execution aliases → switch off `python.exe` and `python3.exe`. Otherwise `python3` opens the Microsoft Store instead of running Python. The `security-guidance` and `hookify` plugins call `python3` in their hooks. They're not enabled now, but they would break if you turned them on.
- `uv` isn't needed. Nothing you have uses it.
- The office skills can also use **LibreOffice** (`soffice`: formula recalculation, doc→PDF) and **Poppler** (`pdftoppm`: PDF→image). Neither was on the old PC. Add them only if a skill asks for them.

### Only if you work on these projects

| Need | Install | For |
|---|---|---|
| **Docker Desktop** (+ WSL2) | `winget install Docker.DockerDesktop` | `ai-content-generation` (docker-compose + Prisma DB), and the Dockerfiles in the Angular 11 repos and `webgl_angle_creator_2025`. You can skip it if you only ever run these with `npm run dev`. |
| **Android Studio + JDK 17** | `winget install Google.AndroidStudio` (it bundles a JDK) | `Maruti Ionic App Project`: Capacitor 5 builds the `android/` folder locally |
| Expo / EAS | `eas-cli` (§3) | `nissan-tv-app`. EAS builds in the cloud, so you need Android Studio only for a local emulator. |

**Prisma** (`ai-content-generation/backend`) installs nothing globally. `prisma` and `@prisma/client` 7 are ordinary project dependencies, so `npm install` and then `npm run dev` (which runs `prisma generate`) is enough. Prisma 7 needs Node ≥ 20.19, so use Node 24. What it needs **outside npm** is the database: **Postgres 16** (plus Redis, which is off by default). It comes from `docker-compose.yml`, so `docker compose up postgres` gives it one at `localhost:5432`. That's the real reason to install Docker. There's no `.env` in that project yet, so `DATABASE_URL` has to be written by hand. `video-share-backend` uses **MongoDB Atlas** (cloud), so it needs no local MongoDB.

**Python: no project needs it.** There are no `.py` files, no `requirements.txt` and no `pyproject.toml` anywhere. It could matter in two edge cases, and neither should come up:
- `node-sass` (`new_Honda_Html`, Node 14) downloads a prebuilt binary. Only if that download fails does it fall back to `node-gyp`, which needs Python and a C++ compiler.
- `bcrypt` 6 (`video-share-backend`) ships prebuilt binaries, so no compile.

Your **projects** don't need Python, but **Claude Code** does: see "Python for Claude" below.

You also don't need: Java beyond Android, Go, Rust, .NET, Bun, yarn, a local MongoDB, or a native Postgres install.

You can also run `winget import -i E:\pc-backup\winget.json` to reinstall everything you had before. It brings back the clutter too, so check the file first.

---

## 7. Link the config

Run this from the repo root. If `E:` survived the format, the repo is already there and you don't need to clone it again.

```powershell
cd E:\shubham-git\neovim-config
New-Item -ItemType Junction -Path "$env:LOCALAPPDATA\nvim"             -Target "$PWD\win\nvim"
New-Item -ItemType Junction -Path "$env:USERPROFILE\.config\wezterm"   -Target "$PWD\win\wezterm"
New-Item -ItemType Junction -Path "$env:USERPROFILE\.config\fastfetch" -Target "$PWD\win\fastfetch"
New-Item -ItemType Junction -Path "$env:LOCALAPPDATA\lazygit"          -Target "$PWD\win\lazygit"

# One-line prompt for the Git Bash inside nvim's floating terminal. Guarded by
# $NVIM, so a plain Git Bash window keeps Git's own prompt.
'[ -n "$NVIM" ] && . /e/shubham-git/neovim-config/win/bash/nvim-prompt.sh' | Add-Content "$HOME\.bashrc" -Encoding ascii

# Use $PROFILE, not a hard-coded Documents path: on a new Windows 11 install,
# OneDrive often redirects Documents to OneDrive\Documents.
New-Item -ItemType Directory -Force (Split-Path $PROFILE) | Out-Null
". `"$PWD\win\powershell\Microsoft.PowerShell_profile.ps1`"" | Set-Content $PROFILE -Encoding utf8
```

Restore shell history and zoxide from the backup:

```powershell
Copy-Item E:\pc-backup\ConsoleHost_history.txt (Get-PSReadLineOption).HistorySavePath
New-Item -ItemType Directory -Force "$env:LOCALAPPDATA\zoxide" | Out-Null
Copy-Item E:\pc-backup\db.zo "$env:LOCALAPPDATA\zoxide\" -ErrorAction SilentlyContinue
```

## 8. First launch and checks

```powershell
nvim --headless "+Lazy! restore" +qa   # install plugins at the lazy-lock.json versions
nvim                                    # Mason installs the LSPs/formatters in the background: watch :Mason
```

Inside nvim:
- `:checkhealth` and look for errors under lazy, mason, nvim-treesitter and telescope
- open a `.tsx` file. Colours mean the treesitter parsers compiled. Hover (`K`) working means ts_ls is running.
- `Ctrl+\` should open **Git Bash**, not cmd.exe

In WezTerm, the prompt should be themed. Also check `r`, `ll`, `Ctrl+Alt+\` (split) and `Ctrl+Alt+h/j/k/l`.
