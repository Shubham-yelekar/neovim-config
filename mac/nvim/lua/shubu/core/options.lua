local set = vim.opt
set.number = true -- Show current line number
set.relativenumber = true -- Show relative line numbers

set.tabstop = 2 -- Tab equals 2 spaces (match VS Code / Prettier)
set.shiftwidth = 2 -- Indent by 2 spaces
set.autoindent = true -- Preserve indentation on new lines
set.expandtab = true -- Convert tabs to spaces

set.ignorecase = true -- Case-insensitive search
set.smartcase = true -- Uppercase makes search case-sensitive

set.termguicolors = true -- Enable true colors
set.background = "dark" -- Use dark theme variants
set.signcolumn = "yes" -- Always show sign column

set.cursorline = true -- Highlight current line
-- set.colorcolumn = "80" -- Show guide at column 80

-- Draw every space as a faint dot (VS Code's "render whitespace: all"). The
-- dots use the Whitespace highlight group, dimmed in colorscheme.lua.
set.list = true
set.listchars = { space = "·", tab = "→ ", trail = "·", nbsp = "␣" }

set.clipboard:append("unnamedplus") -- Use system clipboard

set.backspace = "indent,eol,start" -- Modern backspace behavior
set.keymodel = "startsel,stopsel" -- Shift+arrows select, plain arrows end selection

set.splitbelow = true -- Horizontal splits open below
set.splitright = true -- Vertical splits open right

set.iskeyword:append("-") -- Treat hyphenated words as one word

set.scrolloff = 5 -- Keep 5 lines around cursor (match VS Code)

set.swapfile = false -- Disable swap files
set.backup = false -- Disable backup files
set.undodir = vim.fn.stdpath("data") .. "/undodir" -- Undo file location (cross-platform)
set.undofile = true -- Enable persistent undo

-- Neovim's default sessionoptions omits localoptions, so a restored session comes
-- back without per-buffer local options -- filetype and syntax highlighting are the
-- visible casualties. auto-session warns about this in :checkhealth auto-session;
-- this is the value it recommends (the default plus winpos and localoptions).
set.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,winpos,terminal,localoptions"

set.incsearch = true -- Search while typing
set.updatetime = 50 -- Faster plugin/diagnostic updates
set.wrap = true
set.linebreak = true -- Don't split words
set.breakindent = true -- Preserve indentation
vim.keymap.set({ "n", "v" }, "j", "gj")
vim.keymap.set({ "n", "v" }, "k", "gk")
