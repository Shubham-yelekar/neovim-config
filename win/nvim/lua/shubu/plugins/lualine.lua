return {
  "nvim-lualine/lualine.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  config = function()
    local lualine = require("lualine")
    local lazy_status = require("lazy.status") -- to configure lazy pending updates count

    -- Phosphor has one hue, so modes are told apart by how bright the block
    -- is: normal is plain fg, insert brightens, visual goes pale, command is
    -- the palest, and replace is the full inverted-error white.
    local p = require("shubu.phosphor")
    local colors = {
      blue = p.fg, -- normal
      green = p.bright, -- insert
      violet = p.pale, -- visual
      yellow = p.glow, -- command
      red = p.white, -- replace
      fg = p.fg,
      bg = p.bg1,
      inactive_bg = p.void,
      semilightgray = p.dim,
    }

    local function build_theme()
      local function mode(accent)
        return {
          a = { bg = accent, fg = colors.bg, gui = "bold" },
          b = { bg = colors.bg, fg = colors.fg },
          c = { bg = colors.bg, fg = colors.fg },
        }
      end
      return {
        normal = mode(colors.blue),
        insert = mode(colors.green),
        visual = mode(colors.violet),
        command = mode(colors.yellow),
        replace = mode(colors.red),
        inactive = {
          a = { bg = colors.inactive_bg, fg = colors.semilightgray, gui = "bold" },
          b = { bg = colors.inactive_bg, fg = colors.semilightgray },
          c = { bg = colors.inactive_bg, fg = colors.semilightgray },
        },
      }
    end

    local my_lualine_theme = build_theme()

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

    -- configure lualine with modified theme
    lualine.setup({
      options = {
        theme = my_lualine_theme,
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
        lualine_x = {
          {
            lazy_status.updates,
            cond = lazy_status.has_updates,
            color = { fg = p.glow },
          },
          { "encoding" },
          { "fileformat" },
          { "filetype" },
        },
      },
    })
  end,
}
