
-- Pull in the wezterm API
local wezterm = require("wezterm")

-- This will hold the configuration.
local config = wezterm.config_builder()

local is_windows = wezterm.target_triple:find("windows") ~= nil

-- This is where you actually apply your config choices

-- Load the bundled TTF from ~/.config/wezterm/font instead of relying on a
-- system install. Relative paths resolve against the config file's directory,
-- and font_dirs is searched before system fonts.
config.font_dirs = { "font" }
config.font = wezterm.font("JetBrainsMono Nerd Font Mono")
-- Windows Terminal defaults to 12pt Cascadia Mono. JetBrains Mono has a taller
-- x-height and renders larger at the same point size, so 11 is the closer match.
config.font_size = 11

-- Row spacing. Both of these are multipliers on the metrics the font itself
-- reports, not pixel values, so they travel across font_size changes and
-- across the 1080p/HiDPI split. 1.0 means "whatever JetBrains Mono asks for".
--   line_height < 1.0 tightens rows, > 1.0 opens them up
-- JetBrains Mono already ships a fairly generous ascent+descent, which is why
-- it looks airier than Cascadia Mono at the same point size - so this wants a
-- nudge up for readability, not the 1.2 you would reach for with a tighter
-- face. Windows Terminal exposes the same knob as its "line height" slider.
config.line_height = 1.2

-- The horizontal counterpart, for completeness: widens or narrows the cell
-- without touching glyph size, so it only adds tracking between columns.
config.cell_width = 1.0

-- Match Neovim's catppuccin, since nvim runs with transparent_background
config.color_scheme = "Catppuccin Mocha"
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

config.enable_tab_bar = true

-- Windows Terminal look: tabs, the + button and the min/max/close buttons all
-- share one row where the title bar would normally be.
--   fancy tab bar   = the graphical one with rounded tabs, not the text-mode one
--   INTEGRATED_BUTTONS = pull the window controls into that row
config.use_fancy_tab_bar = true
config.window_decorations = "INTEGRATED_BUTTONS|RESIZE"
config.integrated_title_button_style = "Windows"
config.integrated_title_buttons = { "Hide", "Maximize", "Close" }
config.show_new_tab_button_in_tab_bar = true
config.hide_tab_bar_if_only_one_tab = false

-- The tab bar is chrome, not terminal output, so it wants the system UI font
-- rather than JetBrains Mono - that is a lot of what makes it read as native.
config.window_frame = {
  font = wezterm.font({ family = "Segoe UI", weight = "Regular" }),
  font_size = 12,
  active_titlebar_bg = "#1f1f1f",
  inactive_titlebar_bg = "#1f1f1f",
}

-- Windows Terminal's dark greys: the active tab lifts slightly off the bar,
-- inactive text drops to mid-grey.
config.colors = {
  tab_bar = {
    inactive_tab_edge = "#1f1f1f",
    active_tab = { bg_color = "#2d2d2d", fg_color = "#ffffff" },
    inactive_tab = { bg_color = "#1f1f1f", fg_color = "#a0a0a0" },
    inactive_tab_hover = { bg_color = "#2a2a2a", fg_color = "#ffffff" },
    new_tab = { bg_color = "#1f1f1f", fg_color = "#a0a0a0" },
    new_tab_hover = { bg_color = "#2a2a2a", fg_color = "#ffffff" },
  },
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
      -- Catppuccin Mocha base, mostly opaque. Raise opacity for a darker
      -- terminal, lower it to let more of the picture through.
      source = { Color = "#1e1e2e" },
      width = "100%",
      height = "100%",
      opacity = 0.75,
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

-- Is Neovim the foreground process in this pane?
--
-- Same philosophy as mac/tmux/scripts/lib/nvim-detect.sh: ask the OS what is
-- actually running instead of trusting a flag the editor set earlier. The
-- alternative is smart-splits.nvim's @pane-is-vim variable, and its failure
-- mode is the reason it isn't used on either platform - if nvim is killed
-- rather than quit, the flag stays true and the navigation keys disappear into
-- an editor that is no longer there. A process lookup cannot go stale.
--
-- On Windows WezTerm walks the pane's process tree and reports the deepest
-- foreground descendant, so nvim started from the PowerShell prompt reports
-- nvim.exe here, not powershell.exe.
local function pane_has_nvim(pane)
  local proc = pane:get_foreground_process_name()
  if not proc then
    return false
  end
  local leaf = proc:gsub("\\", "/"):lower():match("([^/]+)$")
  return leaf == "nvim.exe" or leaf == "nvim"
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
  -- shell closes immediately and a build or an unsaved nvim asks first.
  { key = "w", mods = "CTRL|ALT", action = act.CloseCurrentPane({ confirm = true }) },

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
}

-- Ctrl+1 .. Ctrl+8 jump to a tab. These are what options.conf's "Matches
-- Ctrl+1 ... Ctrl+8" comment is about - tmux sets base-index 1 so its window
-- numbers line up with these keys, but no tmux binding was ever written for
-- them. WezTerm tabs are 0-indexed, hence i - 1: Ctrl+1 is the first tab.
for i = 1, 8 do
  table.insert(config.keys, { key = tostring(i), mods = "CTRL", action = act.ActivateTab(i - 1) })
end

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
