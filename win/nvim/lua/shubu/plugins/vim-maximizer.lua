return {
  "szw/vim-maximizer",
  keys = {
    { "<leader>sm", "<cmd>MaximizerToggle<CR>", desc = "Maximize/minimize a split" },
    -- Same toggle, on the chord WezTerm forwards for pane zoom. With nvim in
    -- the pane, Ctrl+Alt+b maximizes the nvim split; with a shell in it, it
    -- zooms the WezTerm pane instead (win/wezterm/wezterm.lua decides which).
    -- So the key always means "make the thing I am looking at fullscreen".
    -- mac/tmux keeps C-M-b unconditional for tmux and leaves this to
    -- <leader>sm alone -- a deliberate difference, not an oversight.
    { "<C-M-b>", "<cmd>MaximizerToggle<CR>", desc = "Maximize/minimize a split" },
  },
}
