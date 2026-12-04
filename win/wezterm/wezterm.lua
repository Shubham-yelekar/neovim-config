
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

config.window_background_opacity = 0.1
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
