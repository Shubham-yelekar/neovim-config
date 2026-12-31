local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({ { import = "shubu.plugins" }, { import = "shubu.plugins.lsp" } }, {
  checker = {
    enabled = true,
    notify = false,
  },
  change_detection = {
    notify = false,
  },
  -- Used for the install screen on a fresh machine, before any plugin exists.
  install = { colorscheme = { "phosphor" } },
})

-- Phosphor lives in this repo (colors/phosphor.lua), so there is no plugin to
-- install. It is applied after lazy.setup on purpose: plugins that load later
-- define their highlights with `default = true`, which leaves the ones set
-- here alone instead of painting over them.
vim.cmd.colorscheme("phosphor")
