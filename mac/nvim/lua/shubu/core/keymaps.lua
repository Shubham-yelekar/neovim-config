vim.g.mapleader = " " -- Set Space as leader key
vim.keymap.set("n", "<leader>cd", vim.cmd.Ex) -- Open netrw file explorer

vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv") -- Move selected lines down
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv") -- Move selected lines up
vim.keymap.set("n", "L", "g_", { desc = "Last non-blank character" })
vim.keymap.set("n", "H", "^", { desc = "First non-blank character" })
vim.keymap.set("n", "J", "mzJ`z") -- Join lines and keep cursor position
vim.keymap.set("n", "<C-d>", "<C-d>zz") -- Half-page down and center cursor
vim.keymap.set("n", "<C-u>", "<C-u>zz") -- Half-page up and center cursor
vim.keymap.set("n", "n", "nzzzv") -- Next search result and center screen
vim.keymap.set("n", "N", "Nzzzv") -- Previous search result and center screen

vim.keymap.set("x", "<leader>p", [["_dP]]) -- Paste without overwriting clipboard
vim.keymap.set("x", "p", [["_dP]]) -- Visual paste over selection WITHOUT clobbering clipboard (Ditto stays intact)
vim.keymap.set("x", "<leader>d", [["_d]]) -- Delete selection without yanking (normal-mode <leader>d is LSP diagnostics)

vim.keymap.set("i", "<C-c>", "<Esc>") -- Use Ctrl+C as Escape
vim.keymap.set({ "n", "i" }, "<C-s>", "<cmd>write<CR><Esc>", { desc = "Save file" })
vim.keymap.set({ "n", "i", "x" }, "<C-a>", "<cmd>%yank +<CR>", { desc = "Copy entire buffer" })

-- Window navigation. Not mapped in terminal mode: floaterm is a floating
-- window, so there is no neighbour to move to, and it binds Ctrl+hjk itself
-- (sidebar, and cycling between terminals).
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Window left" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Window down" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Window up" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- Same chords tmux forwards into Neovim (Ctrl+Alt+hjkl)
vim.keymap.set("n", "<C-M-h>", "<C-w>h", { desc = "Window left" })
vim.keymap.set("n", "<C-M-j>", "<C-w>j", { desc = "Window down" })
vim.keymap.set("n", "<C-M-k>", "<C-w>k", { desc = "Window up" })
vim.keymap.set("n", "<C-M-l>", "<C-w>l", { desc = "Window right" })

-- Resize a split on the requested axis, or hand the key back to tmux.
local function resize(direction, axis, command)
  local current = vim.fn.winnr()
  for _, neighbour in ipairs(axis) do
    if vim.fn.winnr(neighbour) ~= current then
      vim.cmd(command)
      return
    end
  end

  if vim.env.TMUX_PANE then
    vim.system({ "tmux", "resize-pane", "-t", vim.env.TMUX_PANE, "-" .. direction:sub(1, 1), "3" })
  end
end

local horizontal = { "h", "l" }
local vertical = { "j", "k" }
local resize_keys = {
  Left = { horizontal, "vertical resize -3" },
  Right = { horizontal, "vertical resize +3" },
  Up = { vertical, "resize -3" },
  Down = { vertical, "resize +3" },
}

for direction, mapping in pairs(resize_keys) do
  vim.keymap.set("n", "<C-M-" .. direction .. ">", function()
    resize(direction, mapping[1], mapping[2])
  end, { desc = "Resize split or tmux pane " .. direction })
end

vim.keymap.set("n", "Q", "<nop>") -- Disable Ex mode

vim.keymap.set("n", "<leader>k", "<cmd>lnext<CR>zz") -- Next location list item
vim.keymap.set("n", "<leader>j", "<cmd>lprev<CR>zz") -- Previous location list item

vim.keymap.set("n", "<leader>cc", "<cmd>!php-cs-fixer fix % --using-cache=no<CR>") -- Format PHP file

-- Deliberately NOT silent: this leaves you sitting in the command line with the
-- cursor parked between the two slashes, waiting for the replacement text. The
-- desc is what which-key shows -- without it the menu prints the raw
-- :%s/\<<C-R><C-W>\>//gI right-hand side, which is unreadable.
vim.keymap.set(
  "n",
  "<leader>rw",
  [[:%s/\<<C-r><C-w>\>//gI<Left><Left><Left>]],
  { desc = "Replace word under cursor" }
)

vim.keymap.set("n", "<leader>cx", "<cmd>!chmod +x %<CR>", { silent = true }) -- Make file executable (<leader>x* is Trouble)

vim.keymap.set("n", "<leader>y", "<Plug>OSCYankOperator") -- Yank to clipboard over SSH
vim.keymap.set("v", "<leader>y", "<Plug>OSCYankVisual") -- Yank selection over SSH

vim.keymap.set("n", "<leader>rl", "<cmd>source ~/.config/nvim/init.lua<CR>") -- Reload Neovim config

vim.keymap.set("n", "<leader>u", vim.cmd.UndotreeToggle) -- Toggle undo tree

vim.keymap.set("n", "<leader>cl", "<cmd>cclose<CR>") -- Close quickfix window
vim.keymap.set("n", "<leader>co", "<cmd>copen<CR>") -- Open quickfix window
vim.keymap.set("n", "<leader>cn", "<cmd>cnext<CR>zz") -- Next quickfix result
vim.keymap.set("n", "<leader>cp", "<cmd>cprev<CR>zz") -- Previous quickfix result

vim.keymap.set("n", "<leader>li", "<cmd>checkhealth vim.lsp<CR>") -- Check LSP health

vim.keymap.set("n", "<leader>mm", "<cmd>make<CR>") -- Run make in current project

vim.keymap.set("n", "<leader><leader>", "<cmd>Telescope find_files<CR>") -- Quick Open (fuzzy file search, matches VS Code)

-- Briefly highlight yanked text (built-in; no plugin needed)
vim.api.nvim_create_autocmd("TextYankPost", {
  group = vim.api.nvim_create_augroup("HighlightYank", { clear = true }),
  callback = function()
    vim.hl.on_yank({ higroup = "IncSearch", timeout = 200 })
  end,
})
