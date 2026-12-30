return {
  "akinsho/bufferline.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  version = "*",
  opts = {
    options = {
      mode = "tabs",
      separator_style = { "", "" },
    },
    -- bufferline derives its colours from Normal's background, which Phosphor
    -- leaves transparent, so without these it would be guessing from nothing.
    -- A function so the palette is read when bufferline asks - it asks again
    -- on every ColorScheme, so a palette tweak shows up on :colorscheme phosphor.
    highlights = function()
      local p = require("shubu.phosphor")
      local off = { fg = p.dim, bg = p.void }
      local on = { fg = p.white, bg = p.bg2, bold = true, italic = false }

      return {
        fill = { bg = p.void },
        background = off,
        tab = off,
        tab_selected = on,
        tab_close = off,
        buffer_visible = { fg = p.muted, bg = p.void },
        buffer_selected = on,
        close_button = off,
        close_button_visible = off,
        close_button_selected = { fg = p.glow, bg = p.bg2 },
        indicator_selected = { fg = p.glow, bg = p.bg2 },
        modified = { fg = p.pale, bg = p.void },
        modified_visible = { fg = p.pale, bg = p.void },
        modified_selected = { fg = p.glow, bg = p.bg2 },
        separator = { fg = p.void, bg = p.void },
        separator_visible = { fg = p.void, bg = p.void },
        separator_selected = { fg = p.void, bg = p.bg2 },
        tab_separator = { fg = p.void, bg = p.void },
        tab_separator_selected = { fg = p.void, bg = p.bg2 },
      }
    end,
  },
}
