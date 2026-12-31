return {
  "nvim-lualine/lualine.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  config = function()
    local lualine = require("lualine")
    local lazy_status = require("lazy.status") -- to configure lazy pending updates count

    -- Miasma-Phosphor: the bar is a raised bg1 strip like floats and the
    -- cursorline, and each mode gets its own hue on the block so it reads out
    -- of the corner of an eye. Replace takes rust, the colour that already
    -- means "this overwrites something".
    local p = require("shubu.miasma")

    local function mode(accent)
      return {
        a = { bg = accent, fg = p.bg, gui = "bold" },
        b = { bg = p.bg1, fg = p.fg2 }, -- branch, diff, diagnostics; mirrored as y
        c = { bg = p.bg1, fg = p.fg }, -- the file name; mirrored as x
      }
    end
    local theme = {
      normal = mode(p.olive),
      insert = mode(p.sage),
      terminal = mode(p.sage), -- typing into a shell, so insert's colour
      visual = mode(p.gold),
      command = mode(p.orange),
      replace = mode(p.rust),
      inactive = {
        a = { bg = p.void, fg = p.comment, gui = "bold" },
        b = { bg = p.void, fg = p.comment },
        c = { bg = p.void, fg = p.comment },
      },
    }

    -- Short mode labels, so the mode block stays one or two characters wide instead of
    -- eating the left end of the statusline. The keys are lualine's own mode names (see
    -- lualine/utils/mode.lua) -- the visual/select/replace families keep a second letter
    -- so you can still tell charwise from linewise from blockwise at a glance.
    local mode_label = {
      ["NORMAL"] = "N",
      ["O-PENDING"] = "O",
      ["VISUAL"] = "V",
      ["V-LINE"] = "VL",
      ["V-BLOCK"] = "VB",
      ["SELECT"] = "S",
      ["S-LINE"] = "SL",
      ["S-BLOCK"] = "SB",
      ["INSERT"] = "I",
      ["REPLACE"] = "R",
      ["V-REPLACE"] = "VR",
      ["COMMAND"] = "C",
      ["EX"] = "EX",
      ["MORE"] = "M",
      ["CONFIRM"] = "?",
      ["SHELL"] = "!",
      ["TERMINAL"] = "TERM",
    }

    -- Encoding and line endings only earn space when a file is unusual: utf-8
    -- and this platform's native endings (dos here, unix on the mac) say
    -- nothing, so they are hidden.
    local native_ff = vim.fn.has("win32") == 1 and "dos" or "unix"
    local function unusual_encoding()
      local enc = vim.bo.fileencoding
      return enc ~= "" and enc ~= "utf-8"
    end
    local function unusual_fileformat()
      return vim.bo.fileformat ~= native_ff
    end

    lualine.setup({
      options = {
        theme = theme,
        -- No powerline arrows. The thin  /  between components drew as a
        -- loud chevron, and the solid triangles only edge the mode block;
        -- components are told apart by their padding and sections by their
        -- fill, which is enough.
        component_separators = { left = "", right = "" },
        section_separators = { left = "", right = "" },
      },
      sections = {
        lualine_a = {
          {
            "mode",
            -- Fall back to the full name for anything unmapped, so a mode lualine doesn't
            -- recognise shows its raw code rather than vanishing.
            fmt = function(str)
              return mode_label[str] or str
            end,
          },
        },
        lualine_b = {
          "branch",
          {
            "diff",
            -- The Diff* groups are background tints in this scheme, so give the
            -- counts the same colours as the gitsigns column instead.
            diff_color = {
              added = { fg = p.sage },
              modified = { fg = p.string },
              removed = { fg = p.rust },
            },
          },
          "diagnostics",
        },
        lualine_c = {
          {
            "filename",
            path = 1, -- relative to the cwd, so two index.tsx files are told apart
            symbols = { modified = "[+]", readonly = "[RO]", unnamed = "[No Name]", newfile = "[New]" },
          },
        },
        lualine_x = {
          {
            lazy_status.updates,
            cond = lazy_status.has_updates,
            color = { fg = p.orange },
          },
          { "encoding", cond = unusual_encoding },
          -- Words, not the default OS logos: a penguin says less than "LF".
          { "fileformat", cond = unusual_fileformat, symbols = { unix = "LF", dos = "CRLF", mac = "CR" } },
          { "filetype" },
        },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
    })
  end,
}
