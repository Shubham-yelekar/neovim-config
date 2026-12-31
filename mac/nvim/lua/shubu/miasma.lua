-- Miasma-Phosphor palette: xero/miasma.nvim's earthy foregrounds over
-- Phosphor's background ramp (shubu.phosphor), so raised panels keep stepping
-- up off the base instead of sinking below it as miasma's do.
--
-- colors/miasma-phosphor.lua builds the colourscheme from this table, and
-- lualine reads it directly so nothing hardcodes a hex.
--
-- Changes from upstream miasma, all because our base is darker than #222222:
--   string  #685742 -> #ccac88   was 2.5:1 on bg1, now 8:1; the text inside
--                                quotes is often what you are looking for
--   comment #666666 -> #6d6d6d   was 3.0:1 on bg1, now 3.3:1
--   glow    #e4c47a -> #ebd49d   miasma's terminal selection colour (extras/),
--                                used as the top of the scale: cursor, matches

package.loaded["shubu.phosphor"] = nil -- pick up ramp edits on :colorscheme
local ph = require("shubu.phosphor")

return {
  -- backgrounds: Phosphor's ramp (miasma-phosphor-warm swaps in warm tints)
  void = ph.void,
  bg   = ph.bg,
  bg1  = ph.bg1,
  bg2  = ph.bg2,
  bg3  = ph.bg3,

  -- foregrounds: miasma's hues, each lifted one notch (+15% contrast, same
  -- hue and saturation) so code reads brighter on our near-black. Upstream:
  -- fg #d7c483, fg2 #c2c2b0, green #5f875f, olive #78824b, orange #bb7744,
  -- gold #c9a554. The quiet tones (comment, muted) and rust are not lifted.
  fg      = "#e1d2a1", -- text, identifiers (13.2:1)
  fg2     = "#d0d0c1", -- miasma's terminal foreground, a cooler secondary text
  comment = "#6d6d6d",
  string  = "#ccac88", -- 9.3:1
  green   = "#679367", -- keywords, search
  olive   = "#828d51", -- functions, types, numbers
  orange  = "#c28456", -- constants, specials
  rust    = "#b36d43", -- errors, titles
  rust_bright = ph.rust_bright, -- ANSI bright red, shared with Phosphor
  gold    = "#d1b36e", -- declarations, component tags
  glow    = "#ebd49d", -- top of the scale: cursor, matches
  link    = "#468746",
  -- borrowed from Phosphor's hierarchy, not upstream miasma:
  muted   = "#847a52", -- 4.6:1: attributes and punctuation recede, values read
  sage    = "#9bb89b", -- green at 9.2:1: html tags stand out of the markup
  sage_hi = "#b5cbb5", -- green at 11.5:1: return, the top of the keyword scale

  -- same luminance as the ramp above, tinted warm (miasma-phosphor-warm)
  warm = {
    void = "#060604",
    bg   = "#0a0a07",
    bg1  = "#201c0f",
    bg2  = "#2d2715",
    bg3  = "#40381f",
  },
}
