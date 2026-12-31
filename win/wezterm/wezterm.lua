
-- Pull in the wezterm API
local wezterm = require("wezterm")

-- This will hold the configuration.
local config = wezterm.config_builder()

local is_windows = wezterm.target_triple:find("windows") ~= nil

-- This is where you actually apply your config choices

-- Load the bundled TTF from ~/.config/wezterm/font instead of relying on a
-- system install. Relative paths resolve against the config file's directory,
-- and font_dirs is searched before system fonts.
--
-- OpenMono Kinky, with OpenMono Nerd behind it (anomalyco/openmono, SIL OFL -
-- one licence in font/ covers both). Kinky is OpenMono with alternate drawings
-- for ten letters and the zero - a looped k, a long-tailed f, hooked i and l,
-- curved y and q, a slashed 0 - so code reads softer. Everything else (widths,
-- weights, ligatures) is plain OpenMono.
--
-- Kinky has no Nerd Font icons, so OpenMono Nerd is the fallback: anything
-- Kinky lacks - the powerline triangles, devicons, the tab bar's branch glyph
-- - comes from there instead, drawn to the same metrics. One catch the
-- fallback can't fix: like plain OpenMono, Kinky draws arrows, the ellipsis
-- and ~340 other symbols two cells wide, and since it HAS those characters
-- WezTerm uses its versions first. Letters and code are unaffected; if a TUI
-- ever misaligns on an arrow, swap the order to put OpenMono Nerd first.
--
-- font/ carries Regular, Bold, Italic and Bold Italic of both, so bold and
-- italic are real faces here, not synthesised.
config.font_dirs = { "font" }
config.font = wezterm.font_with_fallback({ "OpenMono Kinky", "OpenMono Nerd" })
-- OpenMono is an Iosevka build, which is narrow: at the same point size it
-- sets noticeably smaller than JetBrains Mono did at 11, so it goes up one.
config.font_size = 11

-- Row spacing. Both of these are multipliers on the metrics the font itself
-- reports, not pixel values, so they travel across font_size changes and
-- across the 1080p/HiDPI split. 1.0 means "whatever the font asks for".
--   line_height < 1.0 tightens rows, > 1.0 opens them up
-- Anything above 1.0 makes WezTerm (20240203) clip the bottom pixel row of
-- glyphs at SOME font sizes: the base of b, the foot of I, the underscore and
-- the period vanish, so "being" reads "heing". Which sizes break looks
-- arbitrary (it is how the cell height rounds against the baseline), and no
-- line_height above 1.0 is clean at every size - least of all at the
-- fractional sizes WezTerm's own Ctrl+=/- produce (11 x 1.1^n).
--
-- So the height is paired with a zoom ladder of sizes measured clean at that
-- height, and Ctrl+= / Ctrl+- / Ctrl+0 step along the ladder instead (see
-- zoom_step near config.keys). Measured on this 1080p screen at 100% scaling,
-- by screenshotting "being I_." at each size and comparing its lit pixels
-- with line_height 1.0. A different display scaling changes the pixel sizes,
-- so re-measure there before trusting these.
local ZOOM_LADDERS = {
  [1.0] = { 8, 9, 10, 11, 12, 13, 14 },
  [1.1] = { 8, 9, 10, 11, 12, 13, 14 }, -- clips at 9.25, 9.75, 10.25
  [1.2] = { 8, 9, 9.5, 11, 12, 13, 13.5 }, -- clips at 9.25, 9.75, 10-10.5, 11.5, 14
}
config.line_height = 1.2
local ZOOM = ZOOM_LADDERS[config.line_height]

-- The horizontal counterpart, for completeness: widens or narrows the cell
-- without touching glyph size, so it only adds tracking between columns.
config.cell_width = 1.0

-- ---------------------------------------------------------------------------
-- Colours: Phosphor
-- ---------------------------------------------------------------------------
-- Green on near-black, after a monochrome CRT. One hue, and hierarchy comes
-- from brightness alone: dim for chrome and comments, fg for text, glow for
-- the few things that must be read first. The one exception is rust, for
-- errors and removed lines only (rationale in nvim/lua/shubu/phosphor.lua).
--
-- The same hexes are in nvim/lua/shubu/phosphor.lua. Phosphor is no longer
-- the active scheme (Miasma Phosphor below is), but its background ramp is
-- shared, and the scheme stays defined for switching back.
local phosphor = {
  void   = "#040604", -- window chrome, the darkest fill
  bg     = "#070a08", -- terminal background: soft black, a breath of green
  bg1    = "#082014", -- raised panels
  bg2    = "#0e2d1c", -- inactive tabs, selection
  bg3    = "#16402a", -- hover, borders
  dim    = "#2e6e47", -- comments, line numbers, dotted leaders
  muted  = "#3f9862", -- secondary text, timestamps
  fg     = "#5ad688", -- body text
  bright = "#7ff0a5", -- emphasis
  glow   = "#b8f7cb", -- warnings, the inverted error tag, the cursor
  white  = "#e3fdea", -- reserved for the very top of the scale
  rust        = "#c97a4c", -- errors and removed lines: the only warm hue
  rust_bright = "#e0976a",
}

-- The 16 ANSI slots stay inside the hue too, so git, eza, fastfetch and
-- anything else that colours its own output reads as part of the same screen.
-- Except red: tools use it for errors and for deleted lines in diffs, and a
-- green red made `-` lines in git and lazygit brighter than the `+` lines.
-- Yellow lands on a pale green: tools reach for it when they want attention,
-- and pale is what stands out here.
config.color_schemes = {
  ["Phosphor"] = {
    background = phosphor.bg,
    foreground = phosphor.fg,
    cursor_bg = phosphor.glow,
    cursor_fg = phosphor.bg,
    cursor_border = phosphor.glow,
    selection_bg = phosphor.bg3,
    selection_fg = phosphor.white,
    scrollbar_thumb = phosphor.bg3,
    split = phosphor.dim,
    ansi = {
      phosphor.bg2, -- black
      phosphor.rust, -- red
      phosphor.fg, -- green
      "#a6eebf", -- yellow
      "#45b571", -- blue
      "#6fe39a", -- magenta
      "#94f2b8", -- cyan
      "#8fd6a6", -- white
    },
    brights = {
      phosphor.dim, -- bright black: the grey every tool uses for "less important"
      phosphor.rust_bright, -- bright red
      phosphor.bright, -- bright green
      phosphor.glow, -- bright yellow
      phosphor.fg, -- bright blue
      "#a6eebf", -- bright magenta
      phosphor.glow, -- bright cyan
      phosphor.white, -- bright white
    },
  },
}

-- ---------------------------------------------------------------------------
-- Colours: Miasma Phosphor (active)
-- ---------------------------------------------------------------------------
-- xero/miasma.nvim's earthy foregrounds over Phosphor's background ramp, the
-- same scheme as nvim (colors/miasma-phosphor.lua). Hexes from
-- nvim/lua/shubu/miasma.lua; change them there and here together.
local miasma = {
  void = phosphor.void, bg = phosphor.bg, bg1 = phosphor.bg1,
  bg2 = phosphor.bg2, bg3 = phosphor.bg3,
  fg          = "#e1d2a1", -- text khaki
  comment     = "#6d6d6d", -- grey: comments, inactive chrome
  muted       = "#847a52", -- receding khaki
  string      = "#ccac88", -- tan
  green       = "#679367",
  olive       = "#828d51",
  orange      = "#c28456",
  rust        = "#b36d43", -- errors and removed lines
  rust_bright = phosphor.rust_bright,
  gold        = "#d1b36e", -- "the current one": active tab, focused panel
  glow        = "#ebd49d", -- top of the scale: cursor
  sage        = "#9bb89b",
  sage_hi     = "#b5cbb5",
}

-- The 16 slots are the ones nvim's :terminal and floaterm use, so a shell
-- looks the same inside nvim and out. Red is rust (not miasma's dark brown)
-- so `-` lines and errors read; yellow gold; cyan sage.
config.color_schemes["Miasma Phosphor"] = {
  background = miasma.bg,
  foreground = miasma.fg,
  cursor_bg = miasma.glow,
  cursor_fg = miasma.bg,
  cursor_border = miasma.glow,
  selection_bg = miasma.bg3, -- the same lift as nvim's Visual
  selection_fg = miasma.glow,
  scrollbar_thumb = miasma.bg3,
  split = miasma.comment,
  ansi = {
    miasma.bg2, -- black
    miasma.rust, -- red
    miasma.green, -- green
    miasma.gold, -- yellow
    miasma.olive, -- blue
    miasma.orange, -- magenta
    miasma.sage, -- cyan
    miasma.fg, -- white
  },
  brights = {
    miasma.comment, -- bright black: the grey every tool uses for "less important"
    miasma.rust_bright, -- bright red
    miasma.sage, -- bright green
    miasma.glow, -- bright yellow
    miasma.olive, -- bright blue
    miasma.orange, -- bright magenta
    miasma.sage_hi, -- bright cyan
    miasma.glow, -- bright white
  },
}
config.color_scheme = "Miasma Phosphor"
-- ---------------------------------------------------------------------------
-- Cursor smoothness / latency
-- ---------------------------------------------------------------------------
-- WezTerm's cursor reads as sluggish next to Windows Terminal for three
-- reasons, none of them the cursor itself.
--
-- 1. The renderer. front_end defaults to "OpenGL" (WebGpu was the default for
--    a while and then reverted). OpenGL with a per-pixel-alpha swapchain is
--    the slow path on Windows, and the acrylic backdrop below means every
--    frame is composited by DWM. WebGpu goes out over Dx12 instead, which is
--    what Windows Terminal itself uses.
config.front_end = "WebGpu"

-- 2. Which GPU. This box has an RTX 2080 Ti and an Intel UHD 770, and webgpu
--    asks for a low-power adapter by default - i.e. the iGPU. Ask for the fast
--    one, then pin the discrete Dx12 adapter outright if it is there, so the
--    choice doesn't drift between driver updates. No discrete card (or a
--    non-Windows box) just leaves the power preference to decide.
config.webgpu_power_preference = "HighPerformance"
for _, gpu in ipairs(wezterm.gui.enumerate_gpus()) do
  if gpu.backend == "Dx12" and gpu.device_type == "DiscreteGpu" then
    config.webgpu_preferred_adapter = gpu
    break
  end
end

-- 3. Frame pacing. max_fps defaults to 60. WezTerm only draws on its own tick,
--    so at 60 a keystroke waits up to ~16ms for a frame even though the panel
--    could show it sooner. Going above the refresh rate doesn't add frames,
--    it just shortens that wait - and it gives smear-cursor.nvim's animation
--    enough frames to actually look like a smear instead of three stills.
config.max_fps = 120

-- Blink, for whenever a program asks for a blinking cursor (nvim's guicursor,
-- PSReadLine's vi mode). WezTerm fades the cursor in and out across the blink
-- interval - cursor_blink_ease_* default to "Linear" - and steps that fade at
-- animation_fps, which defaults to 10. A ten-step fade over 800ms is a mushy
-- pulse, not a blink. "Constant" easing with animation_fps = 1 makes it the
-- hard on/off every other terminal does, and 500ms is near the Windows caret
-- rate rather than WezTerm's slower 800.
config.cursor_blink_rate = 500
config.cursor_blink_ease_in = "Constant"
config.cursor_blink_ease_out = "Constant"
config.animation_fps = 1

-- ---------------------------------------------------------------------------
-- Active pane vs. the rest
-- ---------------------------------------------------------------------------
-- The hollow box an unfocused pane draws where its cursor is cannot be turned
-- off. WezTerm hard-codes "block cursor, drawn as an outline" for every pane
-- that doesn't have focus, whatever default_cursor_style says, and there is no
-- option for it upstream: wez/wezterm#7227, "An ability to customize the cursor
-- in the inactive panes is needed", is open and unanswered, and a contributor
-- there says plainly there is no way to configure out-of-focus cursors.
--
-- cursor_thickness does NOT thin that outline, which is what the first attempt
-- here assumed. Its documented scope is "the lines used to render the textual
-- cursor glyph", and the reporter on #7227 found no cursor option reaches the
-- inactive ones at all bar one. It stays only for the focused cursor's weight.
--
-- That one exception is colors.cursor_border (#7227 and #3149, both reporters
-- rather than a maintainer): point it at the background and the outline blends
-- away. Deliberately not done here, because the same key draws a Bar or
-- Underline cursor outright and Neovim switches to a bar in insert mode - it
-- would trade a box on the idle pane for no cursor at all in the one being
-- typed into. It only becomes safe alongside guicursor pinned to a block.
--
-- Worth knowing the box used to look permanent for a different reason: the
-- pane wearing it could not be focused at all, because Ctrl+Alt+hjkl out of
-- Neovim was a dead key. That half is fixed in nvim's core/keymaps.lua, so the
-- box now moves with focus, which is the job it is actually there to do.
config.cursor_thickness = "1pt"

-- Since the box can't be removed, make focus obvious the other way round:
-- dim everything that isn't the active pane. Multipliers against the pane's
-- normal colours, so 1.0 / 1.0 is "no change" - the default is near enough to
-- that to be invisible on a dark scheme, which is why all three panes looked
-- identical. 0.6 brightness is a clear step down without making inactive
-- output unreadable when you glance at it.
config.inactive_pane_hsb = {
  saturation = 0.8,
  brightness = 0.6,
}

-- ---------------------------------------------------------------------------
-- Tab bar
-- ---------------------------------------------------------------------------
-- This used to be a Windows Terminal impersonation: flat #1f1f1f chrome, the
-- fancy (graphical) tab bar, Segoe UI. It matched Windows and clashed with
-- everything below it, which is the terminal's own palette. This is the other
-- direction - a flat text bar in the same palette as the terminal and as Neovim, styled
-- like the footer of a log viewer: no fills, no arrows, just text that gets
-- brighter the more it matters.
--
-- The switch that makes it possible is use_fancy_tab_bar = false. The fancy bar
-- draws its own rounded tab shapes and only lets you pick their fill colours;
-- the retro bar is drawn as terminal cells, so format-tab-title can return
-- arbitrary runs of coloured text.
-- Cost of the switch: the min/max/close buttons stop being native Windows
-- controls and become glyphs drawn in the bar (styled under tab_bar_style
-- below). They still work - same hit targets, same actions.
config.enable_tab_bar = true
config.use_fancy_tab_bar = false
config.hide_tab_bar_if_only_one_tab = false
config.show_new_tab_button_in_tab_bar = true
config.tab_bar_at_bottom = false

-- Window controls stay in the tab bar row, as before.
config.window_decorations = "INTEGRATED_BUTTONS|RESIZE"
config.integrated_title_buttons = { "Hide", "Maximize", "Close" }

-- Default is 16 cells, which truncates anything longer than "ai-showroom" once
-- the marker and index have taken their share.
config.tab_max_width = 32

-- The bar's colours by role, drawn from the `miasma` table up by the font.
-- Tweak a role here to restyle one part of the bar without touching the
-- drawing code below. Same reading as nvim's tab strip (bufferline): grey
-- tabs, the current one raised to bg2 with a gold edge.
local ui = {
  bar = miasma.bg, -- the strip itself: same as the terminal, so it blends in
  tab_fg = miasma.comment, -- inactive tab titles
  index_fg = miasma.bg3, -- inactive tab numbers, quieter than the title
  hover = miasma.bg1, -- hovered tab
  hover_fg = miasma.fg,
  active = miasma.bg2, -- the active tab: a raised panel, as in nvim...
  active_fg = miasma.fg, -- ...with text khaki
  marker = miasma.gold, -- ...and a gold bar on its left edge
  new_tab_fg = miasma.comment,
  status_fg = miasma.comment, -- right status: the directory
  branch_fg = miasma.sage, -- right status: the branch, as in the prompt
  sep_fg = miasma.bg3, -- the dots and rules between things
  close_hover = miasma.rust, -- rust: closing removes something
  wash = miasma.bg, -- veil over a background image
}

-- wezterm.nerdfonts is a generated table and its key names drift between
-- releases; a missing one returns nil and would blow up the concatenation that
-- builds a title. Look the name up, fall back to a plain character if it has
-- been renamed, so a font-table change degrades to a duller bar instead of an
-- error dialog on every launch.
local function nf(name, fallback)
  local glyph = wezterm.nerdfonts[name]
  if glyph and glyph ~= "" then
    return glyph
  end
  return fallback
end

local ICON_BRANCH = nf("dev_git_branch", "")
local MARKER = "\u{258e}" -- left one-quarter block, the active tab's edge

-- A pane's cwd as a plain path. WezTerm learns this from the OSC 7 the
-- PowerShell profile appends to the prompt - the same sequence new splits use
-- to inherit a directory - so no process is spawned to find it.
--
-- Two shapes to cope with: modern wezterm returns a Url userdata with
-- .file_path, older versions return a "file://host/C:/..." string. Both come
-- back percent-encoded and, on Windows, with a leading slash before the drive
-- letter, neither of which you want to show anyone.
local function pane_cwd(pane)
  -- Two different objects end up here. update-status is handed a real Pane,
  -- which exposes get_current_working_dir() as a method; format-tab-title is
  -- handed a PaneInformation, where the same thing is a plain field and the
  -- method does not exist at all. Try both rather than guessing by caller.
  local cwd
  local ok, result = pcall(function()
    return pane:get_current_working_dir()
  end)
  if ok and result then
    cwd = result
  else
    ok, result = pcall(function()
      return pane.current_working_dir
    end)
    if ok and result then
      cwd = result
    end
  end
  if not cwd then
    return nil
  end

  local path
  if type(cwd) == "userdata" then
    path = cwd.file_path
  else
    path = tostring(cwd):gsub("^file://[^/]*", "")
  end
  if not path or path == "" then
    return nil
  end

  path = path:gsub("%%(%x%x)", function(hex)
    return string.char(tonumber(hex, 16))
  end)
  path = path:gsub("\\", "/")
  path = path:gsub("^/([A-Za-z]:)", "%1") -- /C:/Users -> C:/Users
  path = path:gsub("/+$", "")             -- no trailing slash
  return path
end

-- Branch name for a directory, read straight off disk.
--
-- The obvious implementation is wezterm.run_child_process on `git branch
-- --show-current`, and it is the wrong one: update-status fires about once a
-- second per window, and spawning git that often on Windows - where process
-- creation is expensive and Defender inspects each one - shows up as a stutter
-- in the bar. .git/HEAD is a one-line file that says the same thing.
--
-- Walking up from cwd is what git itself does, so a subdirectory of the repo
-- still reports the branch. Three cases at each level:
--   .git/HEAD exists         - ordinary repo
--   .git is a file           - worktree or submodule; it holds "gitdir: <path>"
--   neither                  - go up one
-- A detached HEAD has no ref line, just a sha, so fall back to a short one.
local git_cache = {}

local function read_file(path)
  local handle = io.open(path, "r")
  if not handle then
    return nil
  end
  local data = handle:read("*a")
  handle:close()
  return data
end

local function git_branch(cwd)
  if not cwd then
    return nil
  end

  -- The file read is cheap but not free, and the answer only changes when you
  -- switch branches. One lookup every 3s per directory is plenty.
  local now = os.time()
  local cached = git_cache[cwd]
  if cached and (now - cached.at) < 3 then
    return cached.branch
  end

  local dir = cwd
  local branch = nil
  for _ = 1, 40 do -- bounded, so a malformed path cannot spin forever
    local git = dir .. "/.git"
    local head = read_file(git .. "/HEAD")

    if not head then
      local link = read_file(git)
      local target = link and link:match("gitdir:%s*(.-)%s*$")
      if target then
        target = target:gsub("\\", "/")
        if not target:match("^[A-Za-z]:") and not target:match("^/") then
          target = dir .. "/" .. target -- gitdir may be relative
        end
        head = read_file(target .. "/HEAD")
      end
    end

    if head then
      branch = head:match("ref:%s*refs/heads/(.-)%s*$") or head:match("^(%x%x%x%x%x%x%x)")
      break
    end

    local parent = dir:match("^(.*)/[^/]+$")
    if not parent or parent == "" or parent == dir then
      break
    end
    dir = parent
  end

  git_cache[cwd] = { branch = branch, at = now }
  return branch
end

-- What a tab is called. Preference order:
--   1. a title set by hand (SetTabTitle, or tab_title in a spawned layout)
--   2. the directory the pane is in - stable, and what you actually navigate by
--   3. whatever the pane reports, minus the .exe
local function tab_label(tab)
  if tab.tab_title and #tab.tab_title > 0 then
    return tab.tab_title
  end

  local cwd = pane_cwd(tab.active_pane)
  if cwd then
    local leaf = cwd:match("([^/]+)$")
    if leaf and leaf ~= "" then
      return leaf
    end
    return cwd -- a drive root, "C:"
  end

  local title = tab.active_pane.title or "shell"
  return (title:gsub("%.[Ee][Xx][Ee]$", ""))
end

-- Each tab:
--
--   ▎ 3 neovim-config    1 ai-showroom-v1    2 stylua
--   ^active: raised panel, marker, bright    ^inactive: no fill, dim
--
-- No bold in the chrome, deliberately: a bar that shouts reads as an alarm on
-- a monochrome screen. The marker and the lift are enough.
wezterm.on("format-tab-title", function(tab, _, _, _, hover, max_width)
  local active = tab.is_active
  local bg = active and ui.active or (hover and ui.hover or ui.bar)
  local fg = active and ui.active_fg or (hover and ui.hover_fg or ui.tab_fg)

  -- max_width counts the whole cell budget for this tab: marker + " N " +
  -- title + two trailing spaces is 6 cells of furniture around the title.
  -- The trailing pair is the gap between tabs, since inactive ones have no fill.
  local title = wezterm.truncate_right(tab_label(tab), math.max(max_width - 6, 6))

  return {
    { Background = { Color = bg } },
    { Foreground = { Color = active and ui.marker or bg } },
    { Text = MARKER },
    { Foreground = { Color = active and ui.marker or ui.index_fg } },
    { Text = " " .. (tab.tab_index + 1) .. " " },
    { Foreground = { Color = fg } },
    { Text = title .. "  " },
  }
end)

-- Right-hand status: where you are, then what branch you are on - the same
-- order a prompt puts them in - as plain text: `neovim-config ·  main`.
--
-- This duplicates part of the oh-my-posh prompt on purpose. The prompt scrolls
-- away; the bar does not, and with three panes open it is the only place the
-- answer stays put for the pane that currently has focus.
wezterm.on("update-status", function(window, pane)
  local cwd = pane_cwd(pane)
  local cells = { { Background = { Color = ui.bar } } }

  if cwd then
    table.insert(cells, { Foreground = { Color = ui.status_fg } })
    table.insert(cells, { Text = (cwd:match("([^/]+)$") or cwd) .. " " })
  end

  local branch = git_branch(cwd)
  if branch then
    table.insert(cells, { Foreground = { Color = ui.sep_fg } })
    table.insert(cells, { Text = "· " .. ICON_BRANCH .. " " })
    table.insert(cells, { Foreground = { Color = ui.branch_fg } })
    table.insert(cells, { Text = branch .. " " })
  end

  table.insert(cells, { Text = " " })
  window:set_right_status(wezterm.format(cells))
end)

-- The bar underneath all of the above, plus the + button. active_tab and
-- friends are overridden by format-tab-title for every tab that exists; they
-- stay here as the colours wezterm falls back to if that handler ever errors,
-- so a mistake in it shows up as a plain bar rather than a white one.
config.colors = {
  tab_bar = {
    background = ui.bar,
    active_tab = { bg_color = ui.active, fg_color = ui.active_fg },
    inactive_tab = { bg_color = ui.bar, fg_color = ui.tab_fg },
    inactive_tab_hover = { bg_color = ui.hover, fg_color = ui.hover_fg },
    inactive_tab_edge = ui.bar,
    new_tab = { bg_color = ui.bar, fg_color = ui.new_tab_fg },
    new_tab_hover = { bg_color = ui.hover, fg_color = ui.hover_fg },
  },
}

-- The window buttons, now that they are text rather than native controls.
-- tab_bar_style only looks at these when the retro bar is in use; each value is
-- a preformatted string, so padding and colour are yours to set. Close lights
-- up on hover, the way every other titlebar turns it red.
local function title_button(glyph, fg, bg)
  return wezterm.format({
    { Background = { Color = bg } },
    { Foreground = { Color = fg } },
    { Text = "  " .. glyph .. "  " },
  })
end

local BTN_HIDE = nf("md_window_minimize", "\u{2500}")
local BTN_MAX = nf("md_window_maximize", "\u{25a1}")
local BTN_CLOSE = nf("md_window_close", "\u{2715}")

config.tab_bar_style = {
  window_hide = title_button(BTN_HIDE, ui.tab_fg, ui.bar),
  window_hide_hover = title_button(BTN_HIDE, ui.hover_fg, ui.hover),
  window_maximize = title_button(BTN_MAX, ui.tab_fg, ui.bar),
  window_maximize_hover = title_button(BTN_MAX, ui.hover_fg, ui.hover),
  window_close = title_button(BTN_CLOSE, ui.tab_fg, ui.bar),
  window_close_hover = title_button(BTN_CLOSE, ui.bar, ui.close_hover),
}

-- window_frame is the fancy bar's own styling and is therefore dead weight
-- while use_fancy_tab_bar is false - kept, pointed at the same palette, so
-- flipping that flag back gives you a Phosphor fancy bar rather than the
-- Windows Terminal grey this replaced.
config.window_frame = {
  font = wezterm.font({ family = "Segoe UI", weight = "Regular" }),
  font_size = 12,
  active_titlebar_bg = ui.bar,
  inactive_titlebar_bg = ui.bar,
}

config.window_background_opacity = 0.5
config.macos_window_background_blur = 8

if is_windows then
  -- Without this WezTerm falls back to cmd.exe. PowerShell is the shell that
  -- reads Microsoft.PowerShell_profile.ps1, which is where the zsh-parity setup
  -- lives (oh-my-posh, fastfetch, zoxide, eza, the fzf pickers). Git Bash would
  -- ignore all of it and give you a bare MINGW64 prompt.
  config.default_prog = { "powershell.exe", "-NoLogo" }

  -- macos_window_background_blur does nothing here - it is macOS-only, which is
  -- why the window was see-through but not blurred. Windows 11's equivalent is
  -- a system backdrop. It only shows through when the window itself is fully
  -- transparent, so opacity drops to 0 and the backdrop supplies the tint.
  --
  -- Acrylic, not Mica: Mica samples the wallpaper once and stays near-opaque,
  -- which is why it read as flat grey. Acrylic is the live blur Windows
  -- Terminal uses, so the desktop actually shows through.
  config.window_background_opacity = 1.0
  config.win32_system_backdrop = "Acrylic"
end

-- Background image. Drop any jpg/jpeg/png into win/wezterm/bg/ (gitignored)
-- and it is picked up on the next config reload; the first one by name wins.
-- With an image the window goes opaque - layering acrylic under a picture just
-- makes both muddy - and the image is dimmed twice: brightness pulled down on
-- the image itself, then a near-black wash on top so text stays readable.
-- Nothing in bg/ means the acrylic setup above stays as-is.
local bg_dir = wezterm.config_dir .. "/bg"
local bg_images = {}
for _, pattern in ipairs({ "*.jpg", "*.jpeg", "*.png" }) do
  for _, path in ipairs(wezterm.glob(bg_dir .. "/" .. pattern)) do
    table.insert(bg_images, path)
  end
end
table.sort(bg_images)

if #bg_images > 0 then
  config.window_background_opacity = 1.0
  config.win32_system_backdrop = "Auto"
  config.background = {
    {
      source = { File = bg_images[1] },
      -- Cover: scale to fill, crop the overflow, never tile.
      horizontal_align = "Center",
      vertical_align = "Middle",
      width = "Cover",
      height = "Cover",
      repeat_x = "NoRepeat",
      repeat_y = "NoRepeat",
      hsb = { brightness = 0.15 },
    },
    {
      -- The terminal background, mostly opaque. Raise opacity for a darker
      -- terminal, lower it to let more of the picture through.
      source = { Color = ui.wash },
      width = "100%",
      height = "100%",
      opacity = .6,
    },
  }
end

-- ---------------------------------------------------------------------------
-- Keybindings: panes, navigation, tabs
-- ---------------------------------------------------------------------------
-- These mirror mac/tmux. There, tmux owns panes and every binding is -n (no
-- prefix) on Ctrl+Alt+*; Ghostty clears its own keys so nothing competes.
-- There is no tmux on Windows, so WezTerm's own panes play that role and the
-- same chords drive them:
--
--   mac/tmux/conf/pane.conf            here
--   ---------------------------------  --------------------------------------
--   C-M-\      split-window -h         Ctrl+Alt+\       SplitHorizontal
--   C-M--      split-window -v         Ctrl+Alt+-       SplitVertical
--   C-M-w      kill-pane               Ctrl+Alt+w       CloseCurrentPane
--   C-M-hjkl   pane-nav.sh move        Ctrl+Alt+hjkl    nvim-aware move
--   C-M-arrows pane-nav.sh resize      Ctrl+Alt+arrows  nvim-aware resize
--   C-M-b      resize-pane -Z          Ctrl+Alt+b       zoom / nvim maximizer
--   Prefix+v   copy-mode               Ctrl+Alt+v       ActivateCopyMode
--
-- Two things on the mac side have no counterpart here, deliberately:
--   * The prefix (Ctrl+Space). WezTerm has no prefix concept and every binding
--     above is prefix-free anyway, so there is nothing to carry over.
--   * Ctrl+` and its tmux popup (popup-term.sh). WezTerm has no floating
--     overlay window at all - only tabs and panes - and a tab pretending to be
--     a popup is worse than not having one. The scratch terminal on Windows is
--     Neovim's floaterm instead (plugins/floaterm.lua).
--
-- New splits inherit the current directory without being asked to: the
-- PowerShell profile appends OSC 7 to the prompt, which is how WezTerm learns
-- a pane's cwd - the equivalent of tmux's -c "#{pane_current_path}".

local act = wezterm.action

-- Step the window's font size to the next (dir 1) or previous (dir -1) size
-- on the ZOOM ladder, or back to config.font_size (dir 0). Per window, via
-- config overrides, the same scope as WezTerm's own font-size keys.
local function zoom_step(dir)
  return wezterm.action_callback(function(window)
    local overrides = window:get_config_overrides() or {}
    local cur = overrides.font_size or config.font_size
    local size = cur
    if dir == 0 then
      size = nil
    elseif dir > 0 then
      for _, s in ipairs(ZOOM) do
        if s > cur + 0.01 then size = s break end
      end
    else
      for i = #ZOOM, 1, -1 do
        if ZOOM[i] < cur - 0.01 then size = ZOOM[i] break end
      end
    end
    overrides.font_size = size
    window:set_config_overrides(overrides)
  end)
end

-- Is Neovim the foreground process in this pane?
--
-- Same philosophy as mac/tmux/scripts/lib/nvim-detect.sh: ask the OS what is
-- actually running instead of trusting a flag the editor set earlier. The
-- alternative is smart-splits.nvim's @pane-is-vim variable, and its failure
-- mode is the reason it isn't used on either platform - if nvim is killed
-- rather than quit, the flag stays true and the navigation keys disappear into
-- an editor that is no longer there. A process lookup cannot go stale.
--
-- Windows has no foreground process group, so WezTerm reports the newest
-- process in the pane's tree. That is nvim only until an LSP starts: after
-- that it is node.exe (via a cmd.exe shim nvim spawned), the tab title says
-- node.exe, and a plain name check sends every nvim-aware key to the WezTerm
-- fallback. So walk up from whatever was reported, stopping at the GUI itself.
-- nvim anywhere above counts - that also covers a shell in floaterm, where nvim
-- is still what owns the pane.
local function pane_has_nvim(pane)
  local ok, info = pcall(function()
    return pane:get_foreground_process_info()
  end)
  if not ok or not info then
    return false
  end
  local gui = wezterm.procinfo.pid()
  for _ = 1, 10 do
    local leaf = (info.executable or info.name or ""):gsub("\\", "/"):lower():match("([^/]+)$")
    if leaf == "nvim.exe" or leaf == "nvim" then
      return true
    end
    if not info.ppid or info.ppid == 0 or info.ppid == gui then
      return false
    end
    info = wezterm.procinfo.get_info_for_pid(info.ppid)
    if not info then
      return false
    end
  end
  return false
end

-- Build a binding that forwards the chord to Neovim when Neovim has the pane,
-- and otherwise performs a WezTerm action.
--
-- Forwarding is unconditional once nvim is detected: nvim already at its own
-- edge does nothing, it does not hand off to the neighbouring WezTerm pane.
-- That is what pane-nav.sh does too - it forwards and exits before it ever
-- looks at #{pane_at_left} and friends. (The edge check in that script is for
-- the tmux side, to stop pane selection wrapping around; ActivatePaneDirection
-- does not wrap, so nothing is needed here.)
local function nvim_aware(key, fallback)
  return wezterm.action_callback(function(window, pane)
    if pane_has_nvim(pane) then
      window:perform_action(act.SendKey({ key = key, mods = "CTRL|ALT" }), pane)
    else
      window:perform_action(fallback, pane)
    end
  end)
end

-- WezTerm's own PATH is whatever it was launched with, which is not always the
-- shell's. The winget/MSI install location first, PATH lookup as the fallback.
local NVIM = "nvim"
do
  local installed = "C:/Program Files/Neovim/bin/nvim.exe"
  local handle = io.open(installed, "r")
  if handle then
    handle:close()
    NVIM = installed
  end
end

-- The pipe win/nvim's wezterm_bridge listens on for the nvim in this pane.
-- Pane ids restart at 0 in every wezterm-gui process, and a second process is
-- easy to end up with (GitHub Desktop's "open in editor" starts one), so the
-- pane id alone collides and the request reaches some other window's nvim.
-- The GUI's pid makes it unique; nvim reads the same pid off
-- WEZTERM_UNIX_SOCKET.
local function nvim_pipe(pane)
  return [[\\.\pipe\nvim-wezterm-]] .. wezterm.procinfo.pid() .. "-" .. pane:pane_id()
end

-- Close a pane by asking nvim to quit, not by killing it.
--
-- CloseCurrentPane/CloseCurrentTab kill the pane's process tree and then tear
-- down the ConPTY. With nvim (plus its --embed server and LSP children) in
-- that pane, WezTerm 20240203 can block forever in ClosePseudoConsole waiting
-- on OpenConsole.exe, which is blocked waiting on WezTerm. The window goes Not
-- Responding and dies, taking every other window in that wezterm-gui process
-- with it, and leaves orphaned OpenConsole.exe processes behind.
--
-- Letting nvim exit on its own goes down the normal "process exited" path
-- instead. The request goes over the pipe win/nvim's wezterm_bridge opens,
-- not as typed keys: keys go through nvim's mappings, and <C-\> is floaterm's
-- toggle there. WeztermQuit runs :confirm qa, which prompts for unsaved
-- buffers - a better question than WezTerm's "kill this pane?" ever was.
local function nvim_quit_or(fallback)
  return wezterm.action_callback(function(window, pane)
    if pane_has_nvim(pane) then
      wezterm.background_child_process({
        NVIM,
        "--server",
        nvim_pipe(pane),
        "--remote-expr",
        "v:lua.WeztermQuit()",
      })
    else
      window:perform_action(fallback, pane)
    end
  end)
end

config.keys = {
  -- Splits. Backslash is a vertical divider, the dash a horizontal one, which
  -- is the whole reason pane.conf picked them. Note WezTerm's naming is the
  -- opposite of tmux's and reads as the resulting layout rather than the cut:
  -- SplitHorizontal puts panes side by side (tmux's -h), SplitVertical stacks
  -- them (tmux's -v).
  { key = "\\", mods = "CTRL|ALT", action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
  { key = "-", mods = "CTRL|ALT", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
  -- The same split, bound twice more. key = "-" matches the character the
  -- layout produces, and Windows does not always produce one: with Ctrl and
  -- Alt held, ToUnicode can come back empty for OEM punctuation, and on a
  -- layout with AltGr, Ctrl+Alt is AltGr, so the key composes into something
  -- else entirely. Either way the character binding above never matches, even
  -- though `wezterm show-keys` happily lists it. phys:Minus ignores the layout
  -- and matches the key by position, which is the reliable form here; Subtract
  -- is the numpad key, for when that is the one under your hand.
  { key = "phys:Minus", mods = "CTRL|ALT", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
  { key = "Subtract", mods = "CTRL|ALT", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },

  -- Close the pane. tmux's kill-pane is instant and silent; confirm = true
  -- only prompts when something is still running in the pane, so an idle
  -- shell closes immediately and a build asks first. nvim is asked to quit
  -- instead of being killed; see nvim_quit_or.
  { key = "w", mods = "CTRL|ALT", action = nvim_quit_or(act.CloseCurrentPane({ confirm = true })) },
  -- WezTerm's own close-tab key, same treatment. With nvim focused in a split
  -- this closes nvim's pane rather than the whole tab; press again for the rest.
  { key = "w", mods = "CTRL|SHIFT", action = nvim_quit_or(act.CloseCurrentTab({ confirm = true })) },

  -- Move focus.
  { key = "h", mods = "CTRL|ALT", action = nvim_aware("h", act.ActivatePaneDirection("Left")) },
  { key = "j", mods = "CTRL|ALT", action = nvim_aware("j", act.ActivatePaneDirection("Down")) },
  { key = "k", mods = "CTRL|ALT", action = nvim_aware("k", act.ActivatePaneDirection("Up")) },
  { key = "l", mods = "CTRL|ALT", action = nvim_aware("l", act.ActivatePaneDirection("Right")) },

  -- Resize, 3 cells per press to match tmux's resize-pane -<dir> 3. The
  -- direction is the border's, not the pane's: Left makes the pane narrower,
  -- Up makes it shorter, same as tmux. Inside Neovim the chord is forwarded
  -- and core/keymaps.lua resizes the split by the same amount.
  { key = "LeftArrow", mods = "CTRL|ALT", action = nvim_aware("LeftArrow", act.AdjustPaneSize({ "Left", 3 })) },
  { key = "DownArrow", mods = "CTRL|ALT", action = nvim_aware("DownArrow", act.AdjustPaneSize({ "Down", 3 })) },
  { key = "UpArrow", mods = "CTRL|ALT", action = nvim_aware("UpArrow", act.AdjustPaneSize({ "Up", 3 })) },
  { key = "RightArrow", mods = "CTRL|ALT", action = nvim_aware("RightArrow", act.AdjustPaneSize({ "Right", 3 })) },

  -- Zoom. This is the one place that is deliberately not mac's behaviour: on
  -- mac C-M-b is unconditional tmux zoom, and maximizing an nvim split is a
  -- separate key (<leader>sm). Here the chord is forwarded when nvim has the
  -- pane, so one key means "make this thing fullscreen" at whichever layer you
  -- are actually looking at. <leader>sm still works too.
  { key = "b", mods = "CTRL|ALT", action = nvim_aware("b", act.TogglePaneZoomState) },

  -- Copy mode. WezTerm's copy mode already has the vi keys copy-mode.conf
  -- spells out by hand - v to select, Ctrl+v for a block, y to copy, Enter to
  -- copy and leave - so only the entry key needs binding. tmux used Prefix+v;
  -- WezTerm's own Ctrl+Shift+X keeps working alongside this.
  { key = "v", mods = "CTRL|ALT", action = act.ActivateCopyMode },


  -- Tab cycling. Already WezTerm defaults; spelled out so the tab keys all
  -- live in one place.
  { key = "Tab", mods = "CTRL", action = act.ActivateTabRelative(1) },
  { key = "Tab", mods = "CTRL|SHIFT", action = act.ActivateTabRelative(-1) },

  -- Zoom along ZOOM (top of file), never onto a size that clips at this
  -- line_height. Replaces WezTerm's Increase/Decrease/ResetFontSize.
  -- The SHIFT and "+" forms are WezTerm defaults too, and would otherwise
  -- still step by x1.1 straight onto a clipping size.
  { key = "=", mods = "CTRL", action = zoom_step(1) },
  { key = "=", mods = "CTRL|SHIFT", action = zoom_step(1) },
  { key = "+", mods = "CTRL", action = zoom_step(1) },
  { key = "+", mods = "CTRL|SHIFT", action = zoom_step(1) },
  { key = "-", mods = "CTRL", action = zoom_step(-1) },
  { key = "-", mods = "CTRL|SHIFT", action = zoom_step(-1) },
  { key = "phys:Minus", mods = "CTRL", action = zoom_step(-1) },
  { key = "0", mods = "CTRL", action = zoom_step(0) },
  { key = "0", mods = "CTRL|SHIFT", action = zoom_step(0) },
}

-- Ctrl+1 .. Ctrl+8 jump to a tab. These are what options.conf's "Matches
-- Ctrl+1 ... Ctrl+8" comment is about - tmux sets base-index 1 so its window
-- numbers line up with these keys, but no tmux binding was ever written for
-- them. WezTerm tabs are 0-indexed, hence i - 1: Ctrl+1 is the first tab.
for i = 1, 8 do
  table.insert(config.keys, { key = tostring(i), mods = "CTRL", action = act.ActivateTab(i - 1) })
end

-- ---------------------------------------------------------------------------
-- Ctrl+click a file path -> open it in the Neovim pane
-- ---------------------------------------------------------------------------
-- VS Code's "click a path in the terminal and it opens in the editor", for the
-- layout here: Claude Code (or a build, or rg) in one pane, nvim in another.
--
--   1. hyperlink_rules turn path-looking text into links with an nvimopen:
--      prefix. Claude prints repo-relative paths, often with :line.
--   2. open-uri catches those (and file:// links), resolves them against the
--      clicked pane's cwd, finds the pane in this tab that is running nvim and
--      calls WeztermOpen() in it over the pipe nvim's core/wezterm_bridge.lua
--      listens on. No nvim in the tab: a new split opens one on the file.
--   3. Opening a link moves to Ctrl+click, as in VS Code. With every path now a
--      link, a plain click opening things would fire whenever you click a pane
--      just to focus it.

config.hyperlink_rules = wezterm.default_hyperlink_rules()

-- Anything with a directory separator and an extension, plus an optional
-- :line, :line:col or #Lline (the markdown-link form). URLs are left alone:
-- when rules overlap WezTerm keeps the longest match, which is the http one.
-- No leading \b, so ".config/nvim/init.lua" keeps its dot.
table.insert(config.hyperlink_rules, {
  regex = [[(?:[A-Za-z]:)?[\w.@-]*(?:[/\\][\w.@-]+)+\.[A-Za-z0-9]+(?::\d+(?::\d+)?|#L\d+)?]],
  format = "nvimopen:$0",
})
-- A bare file name only counts with a line number - "init.lua:12" - or every
-- "e.g." and version number would be a link. The extension has to start with a
-- letter, which keeps "127.0.0.1:3000" out.
table.insert(config.hyperlink_rules, {
  regex = [[\b[\w.-]+\.[A-Za-z][A-Za-z0-9]*:\d+\b]],
  format = "nvimopen:$0",
})

-- nvimopen:<path>[:line[:col] | #Lline] or file:///C:/... -> path, line.
-- Lazy matches so a drive letter's colon is never mistaken for the line one.
local function decode_location(uri)
  local text
  if uri:find("^nvimopen:") then
    text = uri:sub(#"nvimopen:" + 1)
  elseif uri:find("^file:") then
    text = uri:gsub("^file://[^/]*", ""):gsub("%%(%x%x)", function(hex)
      return string.char(tonumber(hex, 16))
    end)
    text = text:gsub("^/([A-Za-z]:)", "%1")
  else
    return nil
  end

  local path, line = text:match("^(.-)#L(%d+)$")
  if not path then
    path, line = text:match("^(.-):(%d+):%d+$")
  end
  if not path then
    path, line = text:match("^(.-):(%d+)$")
  end
  return path or text, tonumber(line)
end

-- The pane in the clicked pane's tab that is running nvim, preferring one
-- other than the pane clicked in.
local function find_nvim_pane(pane)
  local ok, tab = pcall(function()
    return pane:tab()
  end)
  if not ok or not tab then
    return nil
  end
  local fallback
  for _, candidate in ipairs(tab:panes()) do
    if pane_has_nvim(candidate) then
      if candidate:pane_id() ~= pane:pane_id() then
        return candidate
      end
      fallback = candidate
    end
  end
  return fallback
end

wezterm.on("open-uri", function(window, pane, uri)
  local path, line = decode_location(uri)
  if not path then
    return -- http(s), mailto: and friends keep the default handling
  end
  local from_file_uri = uri:find("^file:") ~= nil

  path = path:gsub("\\", "/")
  if not path:match("^%a:/") and not path:match("^/") then
    local cwd = pane_cwd(pane)
    if cwd then
      path = cwd .. "/" .. path
    end
  end

  local handle = io.open(path, "r")
  if not handle then
    if from_file_uri then
      return -- not ours to judge; let Windows try
    end
    window:toast_notification("wezterm", "No such file: " .. path, nil, 3000)
    return false
  end
  handle:close()

  local target = find_nvim_pane(pane)
  if not target then
    local args = { NVIM, path }
    if line then
      table.insert(args, 2, "+" .. line)
    end
    pane:split({ direction = "Left", size = 0.5, args = args })
    return false
  end

  -- Single-quoted Vim string: backslashes are literal, quotes are doubled.
  local expr = string.format("v:lua.WeztermOpen('%s', %d)", (path:gsub("'", "''")), line or 0)
  wezterm.background_child_process({
    NVIM,
    "--server",
    nvim_pipe(target),
    "--remote-expr",
    expr,
  })
  target:activate()
  return false
end)

-- Right-click pastes the clipboard, as in mac/tmux.
--
-- tmux needed an if-shell on #{mouse_any_flag} so that applications owning the
-- mouse (Neovim, Yazi) still got their own right-clicks. WezTerm draws that
-- line for you: a mouse binding without mouse_reporting = true is only
-- considered while the application has NOT asked for mouse events, so a
-- right-click inside Neovim goes to Neovim and this never fires.
config.mouse_bindings = {
  {
    event = { Down = { streak = 1, button = "Right" } },
    mods = "NONE",
    action = act.PasteFrom("Clipboard"),
  },

  -- Links open on Ctrl+click only (see the file-path section above). A plain
  -- click still finishes a selection and copies it, as before.
  {
    event = { Up = { streak = 1, button = "Left" } },
    mods = "NONE",
    action = act.CompleteSelection("ClipboardAndPrimarySelection"),
  },
  {
    event = { Up = { streak = 1, button = "Left" } },
    mods = "CTRL",
    action = act.OpenLinkAtMouseCursor,
  },
  -- The same again for panes whose program has asked for the mouse (Claude
  -- Code, nvim), or the click goes to the program and never reaches here.
  -- Swallowing the Down half stops the program seeing a click with no release.
  {
    event = { Up = { streak = 1, button = "Left" } },
    mods = "CTRL",
    mouse_reporting = true,
    action = act.OpenLinkAtMouseCursor,
  },
  {
    event = { Down = { streak = 1, button = "Left" } },
    mods = "CTRL",
    mouse_reporting = true,
    action = act.Nop,
  },
}

-- Start maximized rather than fullscreen. This matters for the backdrop above:
-- acrylic and mica blur whatever sits behind the window, and a fullscreen window
-- has nothing behind it, so DWM stops drawing the effect and you get flat grey.
-- Maximized keeps the taskbar and the blur. F11 still toggles fullscreen.
wezterm.on("gui-startup", function(cmd)
  local _, _, window = wezterm.mux.spawn_window(cmd or {})
  window:gui_window():maximize()
end)

-- and finally, return the configuration to wezterm
return config
