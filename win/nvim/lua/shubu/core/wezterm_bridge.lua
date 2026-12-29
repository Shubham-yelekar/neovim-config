-- Ctrl+click a path in another WezTerm pane (Claude Code, a build log, rg
-- output) and it opens here, at that line - VS Code's terminal links, for a
-- layout where nvim and the terminal are sibling panes rather than one app.
--
-- Two halves:
--   * here: listen on a pipe named after the WezTerm pane this nvim runs in,
--     and expose WeztermOpen(path, line) for the other side to call
--   * win/wezterm/wezterm.lua: turns paths into links, and on Ctrl+click finds
--     the pane running nvim in the same tab and calls WeztermOpen over that
--     pipe with `nvim --server <pipe> --remote-expr`
--
-- The pipe name has to be something WezTerm can work out without asking nvim.
-- WEZTERM_PANE is set by WezTerm for every process in a pane, and WezTerm knows
-- its own pane ids, so the id is the shared key. Pane ids restart at 0 in each
-- wezterm-gui process, though, so the GUI's pid goes in too: WezTerm also sets
-- WEZTERM_UNIX_SOCKET, which ends in gui-sock-<pid>. Missing either means nvim
-- is running somewhere else (VS Code's terminal, a plain console): nothing to do.

local pane = vim.env.WEZTERM_PANE
local gui_pid = (vim.env.WEZTERM_UNIX_SOCKET or ""):match("gui%-sock%-(%d+)$")
if not pane or pane == "" or not gui_pid then
  return
end

-- pcall: a nested nvim (e.g. one started inside floaterm) inherits the same
-- WEZTERM_PANE and fails here because the outer nvim already owns the pipe.
-- That is the right outcome - clicks go to the editor you can see.
pcall(vim.fn.serverstart, [[\\.\pipe\nvim-wezterm-]] .. gui_pid .. "-" .. pane)

-- The window a clicked file should land in: not a float (floaterm, a picker),
-- not a sidebar like neo-tree. The alpha dashboard is a scratch buffer, but
-- replacing it is exactly what you want, so it counts.
local function usable(win)
  if vim.api.nvim_win_get_config(win).relative ~= "" then
    return false
  end
  local buf = vim.api.nvim_win_get_buf(win)
  return vim.bo[buf].buftype == "" or vim.bo[buf].filetype == "alpha"
end

local function pick_window()
  local current = vim.api.nvim_get_current_win()
  if usable(current) then
    return current
  end
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if usable(win) then
      return win
    end
  end
  return current
end

-- WezTerm's close keys call this instead of killing the pane; see nvim_quit_or
-- in win/wezterm/wezterm.lua for why. An RPC call rather than typed keys,
-- because typed keys go through mappings: <C-\> toggles floaterm here, so the
-- usual <C-\><C-n> prefix opened a shell and typed ":confirm qa" into it.
-- Scheduled for the same reason as WeztermOpen, and so the :confirm dialog is
-- drawn by the main loop rather than inside the RPC request.
function _G.WeztermQuit()
  vim.schedule(function()
    vim.cmd("stopinsert")
    pcall(vim.cmd, "confirm qa")
  end)
  return ""
end

-- Called over RPC, so it returns straight away and does the work on the next
-- tick: --remote-expr evaluates under textlock-style restrictions, and an :edit
-- that triggers autocmds (LSP attach, treesitter) is better off outside them.
function _G.WeztermOpen(path, line)
  vim.schedule(function()
    vim.api.nvim_set_current_win(pick_window())
    local ok, err = pcall(vim.cmd.edit, vim.fn.fnameescape(path))
    if not ok then
      vim.notify(tostring(err), vim.log.levels.ERROR)
      return
    end
    if line and line > 0 then
      local last = vim.api.nvim_buf_line_count(0)
      vim.api.nvim_win_set_cursor(0, { math.min(line, last), 0 })
      vim.cmd("normal! zz")
    end
  end)
  return ""
end
