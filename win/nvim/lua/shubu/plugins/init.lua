return {
  "nvim-lua/plenary.nvim", -- lua functions that many plugins use
  -- Monochrome icons: every icon takes DevIconDefault (colors/phosphor.lua)
  -- instead of its filetype's brand colour, which would be the only non-green
  -- thing on screen.
  { "nvim-tree/nvim-web-devicons", opts = { color_icons = false } },
  -- vim-tmux-navigator is mac-only: no tmux here, Ctrl+hjkl is mapped directly in core/keymaps.lua
}
