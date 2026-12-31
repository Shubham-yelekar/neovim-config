local function reveal()
  local path = vim.api.nvim_buf_get_name(0)
  if vim.bo.filetype == "NvimTree" then
    local node = require("nvim-tree.api").tree.get_node_under_cursor()
    path = node and node.absolute_path
  end
  local stat = path and vim.uv.fs_stat(path)
  if not stat then
    path = vim.fn.getcwd()
  end
  local args = stat and stat.type ~= "directory" and { "open", "-R", path } or { "open", path }
  vim.system(args)
end

vim.keymap.set("n", "<leader>eo", reveal, { desc = "Reveal in Finder" })
vim.api.nvim_create_user_command("Reveal", reveal, { desc = "Reveal in Finder" })

local pane = vim.env.TMUX_PANE
if not pane or #vim.api.nvim_list_uis() == 0 then
  return
end

-- Publish Neovim's own socket to this pane. Keep the outer editor reachable
-- when another Neovim starts inside its floating terminal.
local existing = vim.fn.system({ "tmux", "show-options", "-pqv", "-t", pane, "@nvim_server" })
if vim.uv.fs_stat(vim.trim(existing)) then
  return
end
local server = vim.v.servername ~= "" and vim.v.servername or vim.fn.serverstart()
vim.system({ "tmux", "set-option", "-p", "-t", pane, "@nvim_server", server })

local function editor_window()
  local current = vim.api.nvim_get_current_win()
  local fallback
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    local editable = vim.bo[buf].buftype == "" or vim.bo[buf].filetype == "alpha"
    if editable and vim.api.nvim_win_get_config(win).relative == "" then
      if win == current then
        return win
      end
      fallback = fallback or win
    end
  end
  return fallback or current
end

-- Schedule the edit outside the remote expression so file-loading autocmds run normally.
function _G.TmuxOpenFile(path, line)
  vim.schedule(function()
    vim.api.nvim_set_current_win(editor_window())
    local ok, err = pcall(vim.cmd.edit, vim.fn.fnameescape(path))
    if not ok then
      vim.notify(err, vim.log.levels.ERROR)
      return
    end
    vim.api.nvim_win_set_cursor(0, { math.min(line, vim.api.nvim_buf_line_count(0)), 0 })
    vim.cmd("normal! zz")
  end)
  return 1
end
