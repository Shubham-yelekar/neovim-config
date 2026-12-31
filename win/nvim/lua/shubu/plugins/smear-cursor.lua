-- Animated cursor trail. Draws the smear with ordinary text characters, so it
-- works in any terminal - no graphics protocol needed. On in the Windows tree
-- because WezTerm has no cursor shader (the Mac tree leaves it to Ghostty).
return {
  "sphamba/smear-cursor.nvim",
  opts = {

    smear_between_buffers = true,
    smear_between_neighbor_lines = true,
    scroll_buffer_space = true,

    -- The smear is shaded with block characters from the Legacy Computing
    -- block (U+1FB00). OpenMono Nerd has only 4 of that block's ~200 glyphs, so
    -- this stays false - turning it on would render the trail as missing glyphs.
    legacy_computing_symbols_support = false,

    -- Without legacy symbols the plugin fakes the shading by painting cells in
    -- the background colour. It reads that colour from the Normal highlight,
    -- which the colorscheme leaves unset so WezTerm's background shows
    -- through - so the trail would smear black boxes over the transparent
    -- window. This is the colour the background actually is. The trail itself
    -- takes the Cursor highlight, glow in miasma-phosphor, as WezTerm's cursor.
    transparent_bg_fallback_color = require("shubu.miasma").bg,

    -- Defaults are 0.6 / 0.45. Lower and equal makes the tail lag further
    -- behind the cursor and settle more slowly - a longer, lazier smear.
    stiffness = 0.5,
    trailing_stiffness = 0.5,

    matrix_pixel_threshold = 0.5,
  },
}
