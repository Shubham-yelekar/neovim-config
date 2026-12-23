return {
  "catppuccin/nvim",
  name = "catppuccin",
  priority = 1000,
  config = function()
    require("catppuccin").setup({
      flavour = "mocha",
      transparent_background = true,
      custom_highlights = function(colors)
        return {
          -- listchars dots (see options.lua): faint so they don't compete with code
          Whitespace = { fg = colors.surface1 },
        }
      end,
    })
    vim.cmd("colorscheme catppuccin-mocha")
  end,
}
