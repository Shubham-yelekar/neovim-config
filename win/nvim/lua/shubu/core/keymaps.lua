vim.g.mapleader = " " -- Set Space as leader key
vim.keymap.set("n", "<leader>cd", vim.cmd.Ex) -- Open netrw file explorer

-- Reveal the current file in Windows File Explorer with the file selected -
-- VS Code's "Reveal in File Explorer". <leader>ef already does the in-editor
-- version of this against nvim-tree; this is the one that leaves Neovim.
--
-- Three Windows details, each of which was verified by trying the alternative:
--   * Git Bash is the shell here (see core/options.lua), and routing this
--     through it gets the leading "/select," mangled into a Windows path by
--     MSYS. The argv form of jobstart skips the shell entirely, so it cannot
--     happen.
--   * "/select," and the path must be SEPARATE list entries. Gluing them into
--     one "/select,C:\..." token works right up until the path contains a
--     space, at which point libuv wraps the whole token in quotes and explorer
--     silently ignores it - no window, no error. Split, libuv quotes only the
--     path, which is the form explorer actually parses.
--   * explorer.exe wants backslashes, and exits 1 even on success - which is
--     why this is jobstart and not :!, as the latter would report
--     "shell returned 1" every single time.
-- Work out what this buffer is actually pointing at on disk.
--
-- The naive version of this - expand("%:p"), reveal it - looks right and fails
-- badly, because plenty of buffers have a name that is not a file. nvim-tree
-- reports "<cwd>\NvimTree_1" and floaterm reports a "term://..." URL: both
-- non-empty, neither on disk. Handing one to explorer.exe is the worst kind of
-- failure, because explorer still STARTS - so the terminal visibly loses focus
-- - then finds nothing to select and exits without a window or an error.
-- So the test is "does this path exist", never "is this string non-empty".
local function target_path()
  -- In the tree, the interesting path is the node under the cursor, not the
  -- tree buffer itself. This is also the case where reveal is most useful.
  if vim.bo.filetype == "NvimTree" then
    local ok, api = pcall(require, "nvim-tree.api")
    if ok then
      local node = api.tree.get_node_under_cursor()
      if node and node.absolute_path then
        return node.absolute_path
      end
    end
    return vim.fn.getcwd()
  end

  local path = vim.api.nvim_buf_get_name(0)
  if path ~= "" and vim.uv.fs_stat(path) then
    return path
  end

  -- Terminal, scratch, start screen, or a file not written to disk yet: the
  -- working directory is the closest useful thing.
  return vim.fn.getcwd()
end

local function reveal_in_explorer()
  local path = target_path()
  local stat = vim.uv.fs_stat(path)
  if not stat then
    vim.notify("Reveal: no such path on disk: " .. path, vim.log.levels.ERROR)
    return
  end

  path = path:gsub("/", "\\")
  if stat.type == "directory" then
    -- Nothing to select inside it; just open the folder.
    vim.fn.jobstart({ "explorer.exe", path }, { detach = true })
  else
    vim.fn.jobstart({ "explorer.exe", "/select,", path }, { detach = true })
  end
end

vim.keymap.set("n", "<leader>eo", reveal_in_explorer, { desc = "Reveal file in File Explorer" })

vim.api.nvim_create_user_command("Reveal", reveal_in_explorer, {
  desc = "Reveal current file in File Explorer",
})

-- Temporary diagnostic for the "nothing happens" report. Writes what Reveal
-- would actually do into a file under the temp dir - a file rather than a
-- because cmdheight = 0 means a short error can flash past unread. Delete this
-- block once the cause is known.
vim.api.nvim_create_user_command("RevealDebug", function()
  local path = target_path()
  local stat = vim.uv.fs_stat(path)
  local lines = {
    "nvim        = " .. tostring(vim.version()),
    "config dir  = " .. vim.fn.stdpath("config"),
    "buffer name = " .. vim.api.nvim_buf_get_name(0),
    "filetype    = " .. vim.bo.filetype,
    "buftype     = " .. vim.bo.buftype,
    "cwd         = " .. vim.fn.getcwd(),
    "resolved    = " .. tostring(path),
    "exists      = " .. tostring(stat ~= nil),
    "type        = " .. tostring(stat and stat.type),
    "explorer    = " .. tostring(vim.fn.exepath("explorer.exe")),
  }
  local jobid = -1
  if stat then
    local win = path:gsub("/", "\\")
    local argv = stat.type == "directory" and { "explorer.exe", win }
      or { "explorer.exe", "/select,", win }
    jobid = vim.fn.jobstart(argv, { detach = true })
    table.insert(lines, "argv        = " .. vim.inspect(argv))
  end
  table.insert(lines, "jobstart id = " .. tostring(jobid) .. "  (<=0 means it failed to start)")

  local out = os.getenv("TEMP") .. "/reveal-debug.txt"
  vim.fn.writefile(lines, out)
  vim.cmd("noswapfile split " .. vim.fn.fnameescape(out))
end, { desc = "Diagnose Reveal" })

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
-- Two chord sets, as in mac/nvim.
--
--   Ctrl+hjkl      plain, never leaves Neovim
--   Ctrl+Alt+hjkl  the keys the terminal forwards
--
-- The forwarded set is what makes split navigation continuous. On mac, tmux
-- owns the panes and pane-nav.sh decides per keypress whether Ctrl+Alt+hjkl
-- belongs to Neovim or to tmux. There is no tmux on Windows, so WezTerm plays
-- that role: win/wezterm/wezterm.lua checks the pane's foreground process and
-- forwards the chord here only when nvim is really the thing running. Either
-- way, from Neovim's side the deal is identical - the chord arrives already
-- addressed to it, so these are plain <C-w> moves with no edge logic.
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Window left" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Window down" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Window up" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Window right" })
vim.keymap.set("n", "<C-M-h>", "<C-w>h", { desc = "Window left" })
vim.keymap.set("n", "<C-M-j>", "<C-w>j", { desc = "Window down" })
vim.keymap.set("n", "<C-M-k>", "<C-w>k", { desc = "Window up" })
vim.keymap.set("n", "<C-M-l>", "<C-w>l", { desc = "Window right" })

-- Resize, the receiving end of WezTerm's Ctrl+Alt+arrows. mac/tmux forwards
-- these too, but mac/nvim never mapped them, so over there the key is
-- swallowed by the editor and the split never moves; this is that gap closed.
--
-- The direction is the border's, not the pane's, which is how tmux's
-- resize-pane -L/-R/-U/-D reads: Left narrows the window, Right widens it, Up
-- shortens it, Down makes it taller. 3 columns/rows per press, matching the
-- step WezTerm uses for terminal panes so the two layers feel the same.
vim.keymap.set("n", "<C-M-Left>", "<cmd>vertical resize -3<CR>", { desc = "Window narrower" })
vim.keymap.set("n", "<C-M-Right>", "<cmd>vertical resize +3<CR>", { desc = "Window wider" })
vim.keymap.set("n", "<C-M-Up>", "<cmd>resize -3<CR>", { desc = "Window shorter" })
vim.keymap.set("n", "<C-M-Down>", "<cmd>resize +3<CR>", { desc = "Window taller" })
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
