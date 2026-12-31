return {
  "goolord/alpha-nvim",
  event = "VimEnter",
  config = function()
    local alpha = require("alpha")
    local dashboard = require("alpha.themes.dashboard")

    -- Headers
    -- The Neovim logo: slanted block letters with a drop shadow, the diagonals
    -- cut by powerline triangles (U+E0B8-E0BE, so it needs the Nerd Font
    -- WezTerm bundles). Logo by @sunjon
    -- (https://github.com/nvimdev/dashboard-nvim/wiki/Ascii-Header-Text);
    -- this colour cut is @xero's (dotfiles ui/nvim-logo -m), both CC0. The
    -- spans below are that script's ANSI colours, converted to byte ranges.
    local logo = {
      "                                                                    ",
      "       ███████████           █████      ██                    ",
      "      ███████████             █████                            ",
      "      ████████████████ ███████████ ███   ███████    ",
      "     ████████████████ ████████████ █████ ██████████████  ",
      "    █████████████████████████████ █████ █████ ████ █████  ",
      "  ██████████████████████████████████ █████ █████ ████ █████ ",
      " ██████  ███ █████████████████ ████ █████ █████ ████ ██████",
      " ██████   ██  ███████████████   ██ █████████████████",
    }
    -- per line: { byte_start, byte_end, family, original colour }
    local logo_spans = {
      { { 46, 74, "im", "#a7c9ab" } },
      { { 7, 63, "n", "#bb7744" }, { 63, 84, "v", "#396c3f" }, { 84, 122, "im", "#a7c9ab" } },
      { { 6, 64, "n", "#bf7d47" }, { 64, 116, "v", "#3d7444" } },
      { { 6, 45, "n", "#c18350" }, { 45, 48, "shadow_warm", "#5c441e" }, { 48, 91, "eo", "#d6c483" }, { 91, 122, "v", "#417c48" }, { 122, 180, "im", "#98c09d" } },
      { { 5, 44, "n", "#c38950" }, { 44, 96, "eo", "#e0c885" }, { 96, 124, "v", "#45844c" }, { 124, 190, "im", "#a0c4a4" } },
      { { 4, 43, "n", "#c58f56" }, { 43, 64, "eo", "#e2cc86" }, { 64, 76, "shadow_warm", "#5c441e" }, { 76, 103, "eo", "#e2cc86" }, { 103, 128, "v", "#498c51" }, { 128, 190, "im", "#a7c9ab" } },
      { { 2, 47, "n", "#c7955c" }, { 47, 110, "eo", "#e4d088" }, { 110, 132, "v", "#4d9356" }, { 132, 196, "im", "#afcdb3" } },
      { { 1, 43, "n", "#c99b62" }, { 43, 107, "eo", "#e6d48a" }, { 107, 126, "v", "#519b5a" }, { 126, 192, "im", "#b7d1ba" } },
      { { 1, 102, "shadow_warm", "#5c441e" }, { 102, 190, "shadow_cool", "#2e4e2a" } },
    }

    local neovim_text = {
      "                                                     ",
      "  ███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗ ",
      "  ████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║ ",
      "  ██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║ ",
      "  ██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║ ",
      "  ██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║ ",
      "  ╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝ ",
      "                                                     ",
    }

    -- Each letter keeps its own colour family, as in xero's original - N, e/o,
    -- V, i/m, and two shadows - and each family brightens toward the bottom.
    --   "phosphor" maps the families onto the green palette by lightness
    --              (N mid, e/o brightest, V darkest, i/m light), so neighbouring
    --              letters stay distinct without needing to tell hues apart
    --   "miasma"   uses xero's original orange / yellow / green colours, which
    --              are miasma's own (xero made both)
    -- Picked from the active colorscheme each time the highlights are built,
    -- so :colorscheme phosphor brings back the green logo.
    local function style()
      return vim.g.colors_name == "phosphor" and "phosphor" or "miasma"
    end

    local p = require("shubu.phosphor")
    local ramps = { -- { top line, bottom line }
      n = { "#4bbf78", p.bright },
      eo = { p.glow, p.white },
      v = { "#256140", p.muted },
      im = { p.soft, p.pale },
      shadow_warm = { "#1d4d33", "#1d4d33" },
      shadow_cool = { "#133a25", "#133a25" },
    }

    local function mix(a, b, t)
      local function ch(hex, i)
        return tonumber(hex:sub(i, i + 1), 16)
      end
      local out = "#"
      for i = 2, 6, 2 do
        out = out .. string.format("%02x", math.floor(ch(a, i) + (ch(b, i) - ch(a, i)) * t + 0.5))
      end
      return out
    end

    -- One group per family per line. Wrapped in a function and re-run on
    -- ColorScheme, because `:colorscheme` clears every highlight group.
    local function define_logo_hl()
      for line, spans in ipairs(logo_spans) do
        for _, span in ipairs(spans) do
          local fam, original = span[3], span[4]
          local color = original
          if style() == "phosphor" then
            color = mix(ramps[fam][1], ramps[fam][2], (line - 1) / (#logo - 1))
          end
          vim.api.nvim_set_hl(0, ("NvimLogo_%s_%d"):format(fam, line), { fg = color })
        end
      end
    end
    define_logo_hl()
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("NvimLogoHl", { clear = true }),
      callback = define_logo_hl,
    })

    -- The logo is 70 columns; below that it would wrap into noise, so narrow
    -- windows get the block-letter wordmark instead.
    if vim.o.columns >= vim.fn.strdisplaywidth(logo[1]) + 4 then
      dashboard.section.header.val = logo
      local header_hl = {}
      for line, spans in ipairs(logo_spans) do
        header_hl[line] = {}
        for _, span in ipairs(spans) do
          table.insert(header_hl[line], { ("NvimLogo_%s_%d"):format(span[3], line), span[1], span[2] })
        end
      end
      dashboard.section.header.opts.hl = header_hl
    else
      dashboard.section.header.val = neovim_text
    end

    -- Set menu
    dashboard.section.buttons.val = {
      dashboard.button("e", "  > New File", "<cmd>ene<CR>"),
      dashboard.button("SPC ee", "  > Toggle file explorer", "<cmd>NvimTreeToggle<CR>"),
      dashboard.button("SPC ff", "󰱼 > Find File", "<cmd>Telescope find_files<CR>"),
      dashboard.button("SPC fs", "  > Find Word", "<cmd>Telescope live_grep<CR>"),
      dashboard.button("SPC wr", "󰁯  > Restore Session For Current Directory", "<cmd>AutoSession restore<CR>"),
      dashboard.button("SPC wf", "  > Find Session", "<cmd>AutoSession search<CR>"),
      dashboard.button("q", " > Quit NVIM", "<cmd>qa<CR>"),
    }
    -- dashboard.button hardcodes hl_shortcut = "Keyword" and no label colour;
    -- the colorscheme's Alpha* groups are the ones meant for this screen.
    for _, b in ipairs(dashboard.section.buttons.val) do
      b.opts.hl = "AlphaButtons"
      b.opts.hl_shortcut = "AlphaShortcut"
    end

    -- Send config to alpha
    alpha.setup(dashboard.opts)

    -- Disable folding on alpha buffer
    vim.cmd([[autocmd FileType alpha setlocal nofoldenable]])
  end,
}
