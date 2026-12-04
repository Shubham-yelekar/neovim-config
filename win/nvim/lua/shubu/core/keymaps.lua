vim.g.mapleader = " " -- Set Space as leader key
vim.keymap.set("n", "<leader>cd", vim.cmd.Ex) -- Open netrw file explorer

-- Reveal the current file in Windows File Explorer with the file selected -
-- VS Code's "Reveal in File Explorer". <leader>ef already does the in-editor
-- version of this against nvim-tree; this is the one that leaves Neovim.
--
-- Three Windows details make this fussier than it looks:
--   * Git Bash is the shell here (see core/options.lua). Anything routed
--     through it gets MSYS path mangling, which rewrites a leading "/select,"
--     into a Windows path and breaks the flag outright. The argv form of
--     jobstart skips the shell, so that never happens.
--   * explorer.exe parses its own raw command line rather than argv, and wants
--     the flag and the path as a single comma-joined token - hence the
--     concatenation instead of two separate list entries.
--   * It also needs backslashes, and exits 1 even when it succeeds. The exit
--     code is why this is not a :! command: that would print "shell returned 1"
--     on every single use.
vim.keymap.set("n", "<leader>eo", function()
  local path = vim.fn.expand("%:p")
  local args
  if path == "" then
    -- Buffers with no file of their own - nvim-tree, a scratch buffer, the
    -- start screen - have nothing to select, so just open the working dir.
    args = { "explorer.exe", (vim.fn.getcwd():gsub("/", "\\")) }
  else
    args = { "explorer.exe", "/select," .. (path:gsub("/", "\\")) }
  end
  vim.fn.jobstart(args, { detach = true })
end, { desc = "Reveal file in File Explorer" })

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
vim.keymap.set({ "n", "v" }, "<leader>d", [["_d]]) -- Delete without yanking

vim.keymap.set("i", "<C-c>", "<Esc>") -- Use Ctrl+C as Escape

-- Window navigation. Not mapped in terminal mode: floaterm is a floating
-- window, so there is no neighbour to move to, and it binds Ctrl+hjk itself
-- (sidebar, and cycling between terminals).
-- No tmux on Windows, so only the plain Ctrl+hjkl chords - the Ctrl+Alt+hjkl
-- set in mac/nvim exists for tmux forwarding and has nothing to forward here.
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Window left" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Window down" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Window up" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Window right" })
-- Jump back to the last split. Same key as mac/nvim, where <C-\> belongs to
-- floaterm and vim-tmux-navigator's "previous" was moved here.
vim.keymap.set("n", "<leader>\\", "<C-w>p", { desc = "Previous window" })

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
  "<leader>s",
  [[:%s/\<<C-r><C-w>\>//gI<Left><Left><Left>]],
  { desc = "Replace word under cursor" }
)

vim.keymap.set("n", "<leader>x", "<cmd>!chmod +x %<CR>", { silent = true }) -- Make file executable

vim.keymap.set("n", "<leader>y", "<Plug>OSCYankOperator") -- Yank to clipboard over SSH
vim.keymap.set("v", "<leader>y", "<Plug>OSCYankVisual") -- Yank selection over SSH

vim.keymap.set("n", "<leader>rl", "<cmd>source $MYVIMRC<CR>") -- Reload Neovim config (%LOCALAPPDATA%\nvim\init.lua on Windows)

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
