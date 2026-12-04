return {
  "nvim-tree/nvim-tree.lua",
  dependencies = "nvim-tree/nvim-web-devicons",
  config = function()
    local nvimtree = require("nvim-tree")

    -- recommended settings from nvim-tree documentation
    vim.g.loaded_netrw = 1
    vim.g.loaded_netrwPlugin = 1

    -- open Windows File Explorer with the given path selected
    local function reveal_in_explorer(path)
      if not path or path == "" then
        vim.notify("Nothing to reveal in Explorer", vim.log.levels.WARN)
        return
      end

      -- explorer.exe wants an absolute path with backslashes
      path = vim.fn.fnamemodify(path, ":p"):gsub("/+$", "")
      path = path:gsub("/", "\\")

      -- the command line must be  explorer.exe /select,"C:\path\file"
      -- (quotes *inside* the argument), so spawn with verbatim args
      local handle, err = vim.uv.spawn("explorer.exe", {
        args = { '/select,"' .. path .. '"' },
        verbatim = true,
        detached = true,
      })

      if handle then
        handle:unref()
      else
        vim.notify("Could not start explorer.exe: " .. tostring(err), vim.log.levels.ERROR)
      end
    end

    -- splits use nvim-tree's default keys, same as Telescope:
    -- <C-v> = vertical, <C-x> = horizontal, <C-t> = new tab
    nvimtree.setup({
      view = {
        width = 35,
        relativenumber = true,
      },
      -- change folder arrow icons
      renderer = {
        indent_markers = {
          enable = true,
        },
        icons = {
          glyphs = {
            folder = {
              arrow_closed = "", -- arrow when folder is closed
              arrow_open = "", -- arrow when folder is open
            },
          },
        },
      },
      -- with 2+ splits, <CR> shows a letter on each split; press it to choose where the file opens
      actions = {
        open_file = {
          window_picker = {
            enable = true,
          },
        },
      },
      filters = {
        custom = { ".DS_Store" },
      },
      git = {
        ignore = false,
      },
      on_attach = function(bufnr)
        local api = require("nvim-tree.api")
        api.config.mappings.default_on_attach(bufnr)

        -- reveal the node under the cursor in Windows File Explorer
        vim.keymap.set("n", "<leader>eo", function()
          local node = api.tree.get_node_under_cursor()
          reveal_in_explorer(node and (node.link_to or node.absolute_path))
        end, { buffer = bufnr, desc = "Open in Windows Explorer" })
      end,
    })

    -- set keymaps
    local keymap = vim.keymap -- for conciseness

    keymap.set("n", "<leader>ee", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle file explorer" }) -- toggle file explorer
    keymap.set("n", "<leader>ef", "<cmd>NvimTreeFindFileToggle<CR>", { desc = "Toggle file explorer on current file" }) -- toggle file explorer on current file
    keymap.set("n", "<leader>ec", "<cmd>NvimTreeCollapse<CR>", { desc = "Collapse file explorer" }) -- collapse file explorer
    keymap.set("n", "<leader>er", "<cmd>NvimTreeRefresh<CR>", { desc = "Refresh file explorer" }) -- refresh file explorer

    -- outside the tree: reveal the current buffer's file
    keymap.set("n", "<leader>eo", function()
      reveal_in_explorer(vim.api.nvim_buf_get_name(0))
    end, { desc = "Open in Windows Explorer" })
  end
}
