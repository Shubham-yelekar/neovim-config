-- Phosphor palette: green on near-black, after a monochrome CRT.
--
-- One hue. Hierarchy comes from brightness, never from a second colour:
-- dim for chrome and comments, fg for text, glow for the few things that must
-- be read first.
--
-- The one exception is rust, and it means exactly two things: an error, and
-- a removed line. Green-only diffs had removed lines on glow (ANSI red), so
-- what was going away looked brighter than what was coming in, and lazygit's
-- patch view, which colours with plain ANSI red/green, was unreadable. Errors
-- are still the inverted tag, a log viewer's ERROR, just inverted onto rust.
--
-- colors/phosphor.lua builds the colourscheme from this table, and lualine,
-- floaterm and smear-cursor read it directly so nothing hardcodes a hex.
-- The same values live in wezterm/wezterm.lua and powershell/prompt.omp.yaml;
-- change one, change all three.
return {
  void   = "#040604", -- window chrome, the darkest fill
  bg     = "#070a08", -- terminal background, soft black (nvim is transparent over it)
  bg1    = "#082014", -- floats, cursorline, statusline
  bg2    = "#0e2d1c", -- inactive tabs, faint guides
  bg3    = "#16402a", -- selection, hover, scrollbar
  dim    = "#2e6e47", -- comments, line numbers, borders
  muted  = "#3f9862", -- operators, punctuation, secondary text
  soft   = "#8fd6a6", -- properties, fields
  fg     = "#5ad688", -- body text
  bright = "#7ff0a5", -- keywords, functions
  mint   = "#94f2b8", -- types, modules
  pale   = "#a6eebf", -- strings, warnings
  glow   = "#b8f7cb", -- constants, the inverted error tag, the cursor
  white  = "#e3fdea", -- titles, search hits; the top of the scale

  -- The only warm hue: errors and removed lines (miasma's rust, lifted for a
  -- darker base). 6.0:1 on bg, 3.5:1 on bg3.
  rust        = "#c97a4c", -- ANSI red
  rust_bright = "#e0976a", -- ANSI bright red

  -- Diff backgrounds: lifted just enough off bg to tell the three apart.
  diff_add    = "#0c3320",
  diff_change = "#0a2618",
  diff_text   = "#17482f",
  diff_delete = "#221a12", -- rust at 14% over bg
}
