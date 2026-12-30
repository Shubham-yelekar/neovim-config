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

-- Move lines up/down, as VS Code's Alt+Up/Down. Alt+j/k does the same, and
-- both take a count: 5<A-j> moves the line 5 down, 3J in visual moves the
-- selection 3 down. == / gv=gv reindent after.
local move_sel_down = [[:<C-u>execute "'<,'>move '>+" . v:count1<CR>gv=gv]]
local move_sel_up = [[:<C-u>execute "'<,'>move '<-" . (v:count1 + 1)<CR>gv=gv]]
for _, keys in ipairs({ { "<A-j>", "<A-k>" }, { "<A-Down>", "<A-Up>" } }) do
  local down, up = keys[1], keys[2]
  vim.keymap.set("n", down, "<cmd>execute 'move .+' . v:count1<CR>==", { desc = "Move line down" })
  vim.keymap.set("n", up, "<cmd>execute 'move .-' . (v:count1 + 1)<CR>==", { desc = "Move line up" })
  vim.keymap.set("i", down, "<Esc><cmd>move .+1<CR>==gi", { desc = "Move line down" })
  vim.keymap.set("i", up, "<Esc><cmd>move .-2<CR>==gi", { desc = "Move line up" })
  vim.keymap.set("v", down, move_sel_down, { desc = "Move selection down" })
  vim.keymap.set("v", up, move_sel_up, { desc = "Move selection up" })
end
vim.keymap.set("v", "J", move_sel_down, { desc = "Move selection down" })
vim.keymap.set("v", "K", move_sel_up, { desc = "Move selection up" })

-- Copy lines up/down, as VS Code's Shift+Alt+Up/Down: duplicate the line (or
-- selection) and land on the copy, same column. `[V`] reselects the copied block.
local function copy_line(down)
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  vim.cmd(down and "copy ." or "copy .-1")
  vim.api.nvim_win_set_cursor(0, { down and row + 1 or row, col })
end
vim.keymap.set({ "n", "i" }, "<S-A-Down>", function() copy_line(true) end, { desc = "Copy line down" })
vim.keymap.set({ "n", "i" }, "<S-A-Up>", function() copy_line(false) end, { desc = "Copy line up" })
vim.keymap.set("v", "<S-A-Down>", ":<C-u>'<,'>copy '><CR>`[V`]", { desc = "Copy selection down" })
vim.keymap.set("v", "<S-A-Up>", ":<C-u>'<,'>copy '<-1<CR>`[V`]", { desc = "Copy selection up" })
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
-- addressed to it.
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Window left" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Window down" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Window up" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- ...with one thing the plain set does not need: a way back OUT.
--
-- WezTerm's forwarding is one-shot. wezterm.lua hands the chord over the
-- moment it sees nvim.exe in the pane and then takes no further part -
-- "forwarding is unconditional once nvim is detected", as the comment there
-- puts it. So at the edge of the Neovim layout, or with no splits open at
-- all, <C-w>l finds no neighbour, does nothing, and the key is simply eaten.
-- Moving from the Neovim pane out to a neighbouring WezTerm pane was
-- therefore impossible, while moving the other way worked fine, because a
-- shell pane never matches pane_has_nvim and falls through to WezTerm's own
-- ActivatePaneDirection. One-way navigation, and the pane you could not reach
-- sat there wearing the hollow unfocused-cursor box.
--
-- On mac vim-tmux-navigator closes this loop, telling tmux to switch panes
-- when the move hits the edge of the editor. Nothing played that part on
-- Windows. This is that missing half: try the window move, and if the cursor
-- did not land somewhere new, pass the move back to WezTerm.
local wezterm_dir = { h = "Left", j = "Down", k = "Up", l = "Right" }

-- `wezterm cli` resolves "the current pane" from $WEZTERM_PANE, so this guard
-- is not cosmetic: run outside WezTerm the variable is unset and the CLI
-- would go and act on whatever pane it found instead of being a no-op.
local function in_wezterm()
  return vim.env.WEZTERM_PANE ~= nil
end

local function nav(key)
  return function()
    local from = vim.api.nvim_get_current_win()
    vim.cmd.wincmd(key)

    -- Still in the same window: the move found no neighbour inside Neovim.
    if vim.api.nvim_get_current_win() == from and in_wezterm() then
      vim.system({ "wezterm", "cli", "activate-pane-direction", wezterm_dir[key] })
    end
  end
end

vim.keymap.set("n", "<C-M-h>", nav("h"), { desc = "Window/pane left" })
vim.keymap.set("n", "<C-M-j>", nav("j"), { desc = "Window/pane down" })
vim.keymap.set("n", "<C-M-k>", nav("k"), { desc = "Window/pane up" })
vim.keymap.set("n", "<C-M-l>", nav("l"), { desc = "Window/pane right" })

-- Resize, the receiving end of WezTerm's Ctrl+Alt+arrows. mac/tmux forwards
-- these too, but mac/nvim never mapped them, so over there the key is
-- swallowed by the editor and the split never moves; this is that gap closed.
--
-- The direction is the border's, not the pane's, which is how tmux's
-- resize-pane -L/-R/-U/-D reads: Left narrows the window, Right widens it, Up
-- shortens it, Down makes it taller. 3 columns/rows per press, matching the
-- step WezTerm uses for terminal panes so the two layers feel the same.
--
-- These have exactly the same dead end as the movement keys above, for the
-- same reason, so they hand off the same way: a lone Neovim window cannot be
-- resized, so the divider that should move is WezTerm's.
local resize_cmd = {
  Left = "vertical resize -3",
  Right = "vertical resize +3",
  Up = "resize -3",
  Down = "resize +3",
}

-- Which way you have to be split for the resize to mean anything: you cannot
-- move a horizontal divider without a window beside you, or a vertical one
-- without a window above or below.
local resize_axis = { Left = { "h", "l" }, Right = { "h", "l" }, Up = { "j", "k" }, Down = { "j", "k" } }

-- winnr("h") answers "which window is to my left", and returns the CURRENT
-- window number when there is none - so "it answered itself" means no
-- neighbour that way.
local function has_neighbour(dirs)
  local here = vim.fn.winnr()

  for _, dir in ipairs(dirs) do
    if vim.fn.winnr(dir) ~= here then
      return true
    end
  end

  return false
end

local function resize(direction)
  return function()
    -- Ask the layout rather than resizing and measuring whether anything
    -- moved, which looks equivalent and is not: `resize -3` on a lone window
    -- is NOT a no-op. Neovim shrinks the window and hands the freed rows to
    -- the command line, so the height really does change - with cmdheight = 0
    -- (see core/options.lua) that means a 3-line command area appearing out
    -- of nowhere, and the WezTerm pane never resizing. Measuring would also
    -- have to run the command first, so there is no undoing it afterwards.
    if has_neighbour(resize_axis[direction]) then
      vim.cmd(resize_cmd[direction])
    elseif in_wezterm() then
      vim.system({ "wezterm", "cli", "adjust-pane-size", "--amount", "3", direction })
    end
  end
end

vim.keymap.set("n", "<C-M-Left>", resize("Left"), { desc = "Window/pane narrower" })
vim.keymap.set("n", "<C-M-Right>", resize("Right"), { desc = "Window/pane wider" })
vim.keymap.set("n", "<C-M-Up>", resize("Up"), { desc = "Window/pane shorter" })
vim.keymap.set("n", "<C-M-Down>", resize("Down"), { desc = "Window/pane taller" })

-- Jump back to the last split. Same key as mac/nvim, where <C-\> belongs to
-- floaterm and vim-tmux-navigator's "previous" was moved here.
vim.keymap.set("n", "<leader>\\", "<C-w>p", { desc = "Previous window" })

vim.keymap.set("n", "Q", "<nop>") -- Disable Ex mode

vim.keymap.set("n", "<leader>k", "<cmd>lnext<CR>zz") -- Next location list item
vim.keymap.set("n", "<leader>j", "<cmd>lprev<CR>zz") -- Previous location list item

vim.keymap.set("n", "<leader>cc", "<cmd>!php-cs-fixer fix % --using-cache=no<CR>") -- Format PHP file
vim.keymap.set({"n", "i"}, "<C-s>", "<cmd>w<CR><Esc>", {desc = "Save File"})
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

vim.keymap.set("n", "<leader>rl", "<cmd>source $MYVIMRC<CR>") -- Reload Neovim config (%LOCALAPPDATA%\nvim\init.lua on Windows)

vim.keymap.set("n", "<leader>u", vim.cmd.UndotreeToggle) -- Toggle undo tree

vim.keymap.set("n", "<leader>cl", "<cmd>cclose<CR>") -- Close quickfix window
vim.keymap.set("n", "<leader>co", "<cmd>copen<CR>") -- Open quickfix window
vim.keymap.set("n", "<leader>cn", "<cmd>cnext<CR>zz") -- Next quickfix result
vim.keymap.set("n", "<leader>cp", "<cmd>cprev<CR>zz") -- Previous quickfix result

vim.keymap.set("n", "<leader>li", "<cmd>checkhealth vim.lsp<CR>") -- Check LSP health
vim.keymap.set({ "n", "i", "v" }, "<C-a>", "<cmd>%y+<CR>", { desc = "Copy entire buffer" }) -- Copy entire buffer to clipboard
vim.keymap.set("n", "<leader>mm", "<cmd>make<CR>") -- Run make in current project

vim.keymap.set("n", "<leader><leader>", "<cmd>Telescope find_files<CR>") -- Quick Open (fuzzy file search, matches VS Code)

-- Briefly highlight yanked text (built-in; no plugin needed)
vim.api.nvim_create_autocmd("TextYankPost", {
  group = vim.api.nvim_create_augroup("HighlightYank", { clear = true }),
  callback = function()
    vim.hl.on_yank({ higroup = "IncSearch", timeout = 200 })
  end,
})
