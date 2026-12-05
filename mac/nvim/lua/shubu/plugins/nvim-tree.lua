return {
  "nvim-tree/nvim-tree.lua",
  dependencies = "nvim-tree/nvim-web-devicons",
  config = function()
    local nvimtree = require("nvim-tree")

    -- recommended settings from nvim-tree documentation
    vim.g.loaded_netrw = 1
    vim.g.loaded_netrwPlugin = 1

    -- Splits keep nvim-tree's default keys and gain two more sets on top.
    -- Telescope takes the same keys, so the picker in front of you does not
    -- matter:
    --   <C-v>  \  Alt+\   beside this window
    --   <C-x>  -  Alt+-   below this window
    --   <C-t>             new tab
    -- All of it is bound in on_attach below, together with the trade-off that
    -- taking - requires and the reason the Alt pair exists at all.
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
              arrow_closed = "", -- arrow when folder is closed
              arrow_open = "", -- arrow when folder is open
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

        -- The pane keys, so opening a file splits the way splitting a
        -- WezTerm or tmux pane does: the backslash is a vertical divider, so
        -- the file opens beside the tree; the dash is a horizontal one, so it
        -- opens below. Telescope's picker takes the same two keys.
        --
        -- nvim-tree ships - as "Up" - move the tree root to the parent
        -- directory. It is the inverse of <C-]> ("CD" into the node under the
        -- cursor) and nothing else is bound to it, so losing it would leave
        -- the root able to descend but never climb back out. It moves to _
        -- instead: Shift and the same physical key. (u was the other
        -- candidate and is taken, by "Rename: Full Path".)
        --
        -- These carry the same opts the plugin gives its own mappings, nowait
        -- included: without it - would sit and wait to see whether a longer
        -- sequence was coming.
        local function opts(desc)
          return {
            buffer = bufnr,
            desc = "nvim-tree: " .. desc,
            noremap = true,
            silent = true,
            nowait = true,
          }
        end

        vim.keymap.set("n", "\\", api.node.open.vertical, opts("Open: Vertical Split"))
        vim.keymap.set("n", "-", api.node.open.horizontal, opts("Open: Horizontal Split"))
        vim.keymap.set("n", "_", api.tree.change_root_to_parent, opts("Up"))

        -- The same two splits on Alt, which is the pair Telescope takes as
        -- well: one chord, both pickers, nothing to remember about which is in
        -- front of you. Same keys as win/nvim, so the two platforms agree.
        --
        -- Nothing competes for them here. tmux owns Ctrl+Alt+\ and Ctrl+Alt+-
        -- for its own splits (conf/pane.conf), but that is Ctrl+Alt; plain Alt
        -- it passes straight through, and Ghostty binds no Alt chords at all.
        --
        -- Option IS Alt on this machine only because
        -- ghostty/modules/window.config sets macos-option-as-alt = true.
        -- Without it macOS composes Option+\ into "<<" and Option+- into an
        -- en dash, and these mappings would never fire - the character would
        -- just be inserted instead.
        vim.keymap.set("n", "<M-Bslash>", api.node.open.vertical, opts("Open: Vertical Split"))
        vim.keymap.set("n", "<M-->", api.node.open.horizontal, opts("Open: Horizontal Split"))
      end,
    })

    -- set keymaps
    local keymap = vim.keymap -- for conciseness

    keymap.set("n", "<leader>ee", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle file explorer" }) -- toggle file explorer
    keymap.set("n", "<leader>ef", "<cmd>NvimTreeFindFileToggle<CR>", { desc = "Toggle file explorer on current file" }) -- toggle file explorer on current file
    keymap.set("n", "<leader>ec", "<cmd>NvimTreeCollapse<CR>", { desc = "Collapse file explorer" }) -- collapse file explorer
    keymap.set("n", "<leader>er", "<cmd>NvimTreeRefresh<CR>", { desc = "Refresh file explorer" }) -- refresh file explorer
  end
}
