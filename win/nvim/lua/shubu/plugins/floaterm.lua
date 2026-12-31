-- floaterm paints its UI with NvChad/base46 highlight groups (exdarkbg,
-- exblack2bg, exdarkborder, exred, ...). volt generates them in
-- volt/highlights.lua, and without NvChad's base46 cache it derives the whole
-- palette from Normal's background:
--
--   local normal_bg = api.nvim_get_hl(0, { name = "Normal" }).bg
--   normal_bg = hexadecimal_to_hex(normal_bg)   -- nil becomes "#000000"
--   local darker_bg = lighten(normal_bg, -3)
--
-- Our colorscheme leaves Normal transparent, so Normal HAS no bg, that nil
-- turns into #000000, and every panel collapses to pure black instead of the
-- solid two-tone panels in the upstream screenshots.
--
-- So map the groups onto the miasma-phosphor palette by hand. With border =
-- true (below) only a few of the ex* groups are still drawn; the Floaterm*
-- groups are ours, for the lazygit-style restyle further down.
local function set_floaterm_hl()
  local p = require("shubu.miasma")

  local groups = {
    exblack2bg = { bg = p.void },
    exblack2border = { fg = p.void, bg = p.void },
    exdarkbg = { bg = p.bg },
    xdarkbg = { bg = p.bg }, -- floaterm typos this one in ui.lua
    exdarkborder = { fg = p.bg, bg = p.bg },
    exred = { fg = p.gold },
    exgreen = { fg = p.sage },
    exblue = { fg = p.fg },

    -- No fill: the panels sit on the terminal's own background and only
    -- the borders frame them, as in lazygit.
    FloatermPanel = { fg = p.fg },
    -- lazygit's borders: the focused panel gold, the rest a quiet grey.
    FloatermBorder = { fg = p.comment },
    FloatermBorderActive = { fg = p.gold, bold = true },
    -- Terminal list, read like the tab strip: the current one is a raised
    -- bg2 row with the gold side edge, a gold number and its name in bold
    -- text; the rest are grey on no fill.
    FloatermTab = { fg = p.comment },
    FloatermTabSel = { fg = p.fg, bg = p.bg2, bold = true },
    FloatermTabSelNum = { fg = p.gold, bg = p.bg2, bold = true },
    FloatermTabEdge = { fg = p.gold, bg = p.bg2 },
    FloatermTitle = { fg = p.fg, bold = true },
    FloatermRule = { fg = p.bg3 }, -- the soft line above the hints
    FloatermHint = { fg = p.comment, italic = true },
  }

  for name, val in pairs(groups) do
    vim.api.nvim_set_hl(0, name, val)
  end
end

-- floaterm builds its sidebar and title bar from two layout functions
-- (floaterm/ui.lua), read off floaterm.layout at draw time, so replacing them
-- there is enough. Same structure as upstream, different highlights, and the
-- bar loses its memory and clock readouts: the terminal's name is all it says.
local function sidebar_lines()
  local state = require("floaterm.state")
  local utils = require("floaterm.utils")
  local voltui = require("volt.ui")
  local lines = {}

  for i, t in ipairs(state.terminals) do
    local on = state.buf == t.buf
    local hl = on and "FloatermTabSel" or "FloatermTab"
    local click = { click = function() utils.switch_buf(t.buf) end }
    -- Same marks as bufferline's current tab: the ▎ edge, then a plain digit
    -- (the number key that jumps to it) and the name.
    local line = {
      { on and "▎" or " ", on and "FloatermTabEdge" or hl },
      { " " .. i .. "  ", on and "FloatermTabSelNum" or hl, click },
      { t.name or "Terminal", hl, click },
      { "_pad_", hl }, -- padded in the row's colour, so the raised row is full width
    }
    table.insert(lines, voltui.hpad(line, 18))
  end

  for _ = 1, state.h - #lines - 2 do
    table.insert(lines, {})
  end

  table.insert(lines, voltui.separator("─", 18, "FloatermRule"))
  table.insert(lines, { { " a add  e edit", "FloatermHint" } })
  return lines
end

local function bar_lines()
  local state = require("floaterm.state")
  local term = require("floaterm.utils").get_term_by_key(state.buf)[2]
  return { { { " " .. term.name, "FloatermTitle" } } }
end

-- floaterm hardcodes border = "single" and paints borders with plain Comment,
-- so after it opens: round the corners, clear the panel fills, and make
-- the focused panel's border gold. Called on open and on every WinEnter while
-- the float is up, so the gold follows focus between sidebar and terminal the
-- way lazygit's active panel does.
local function restyle()
  local ok, state = pcall(require, "floaterm.state")
  if not (ok and state.volt_set) then
    return
  end

  local side = state.sidewin
  if not (side and vim.api.nvim_win_is_valid(side)) then
    return
  end
  -- Upstream leaves a one-column gap between the sidebar's border and the
  -- other two, and a blank row between the title bar and the terminal, and
  -- the editor's text shows through both. One column left and one row up
  -- (one row taller, so the bottom stays put) makes every border flush, as
  -- lazygit's panels are.
  local col = vim.api.nvim_win_get_width(side) + 1
  local height = state.h - 2
  local place = {
    sidewin = {},
    barwin = { relative = "win", win = side, row = -1, col = col },
    win = { relative = "win", win = side, row = 1, col = col, height = height },
  }

  local cur = vim.api.nvim_get_current_win()
  for _, key in ipairs({ "sidewin", "barwin", "win" }) do
    local win = state[key]
    if win and vim.api.nvim_win_is_valid(win) then
      local border = win == cur and "FloatermBorderActive" or "FloatermBorder"
      vim.api.nvim_win_set_config(win, vim.tbl_extend("force", place[key], { border = "rounded" }))
      if key == "sidewin" then
        -- The sidebar draws through floaterm's own highlight namespace, which
        -- outranks 'winhighlight', so override inside the namespace instead.
        vim.api.nvim_set_hl(state.ns, "Normal", { link = "FloatermPanel" })
        vim.api.nvim_set_hl(state.ns, "FloatBorder", { link = border })
      else
        vim.wo[win].winhl = "Normal:FloatermPanel,FloatBorder:" .. border
      end
    end
  end

  -- A terminal window floaterm reopens (switching terminals) is created from
  -- these opts, so round them too.
  if state.term_win_opts then
    state.term_win_opts.border = "rounded"
    state.term_win_opts.col = col
    state.term_win_opts.row = 1
    state.term_win_opts.height = height
  end
end

-- floaterm keeps an open/closed flag (state.volt_set) beside the three window
-- ids it opened, and nothing ever reconciles the two. toggle() trusts the flag:
--
--   if state.volt_set then api.nvim_win_close(state.win, false) ...
--
-- So the moment the float's windows go away by any route other than volt's own
-- close key -- :q or :close inside the float, a "close every floating window"
-- autocmd, or the WinClosed -> delete_term handler erroring out mid-teardown --
-- the flag stays true while the ids go dead. The next toggle calls
-- nvim_win_close on a dead id and throws "Invalid window id: 1007", and because
-- it throws BEFORE clearing the flag it throws again on every press after that.
-- The terminal is then unreachable until nvim restarts.
--
-- So reconcile before delegating, and fall back to a hard reset if it still
-- throws, to guarantee a press always leaves the state usable for the next one.
local function floaterm_state()
  local ok, state = pcall(require, "floaterm.state")
  return ok and state or nil
end

-- close_timers() dereferences state.bar_redraw_timer unconditionally and
-- open() is the only thing that creates it, so guard on its presence rather
-- than blanket-pcall, and a genuine libuv error still surfaces.
local function stop_timer(state)
  if state.bar_redraw_timer then
    pcall(require("floaterm.utils").close_timers)
    state.bar_redraw_timer = nil
  end
end

-- toggle() closes all three, so any one of them being dead is enough to make
-- it throw -- and which one dies is not predictable: closing the sidebar by
-- hand leaves nvim to reparent the terminal window rather than take it down
-- with its anchor, so the survivor set varies by route.
local function wins_intact(state)
  for _, key in ipairs { "win", "barwin", "sidewin" } do
    local win = state[key]
    if not (win and vim.api.nvim_win_is_valid(win)) then
      return false
    end
  end

  return true
end

local function close_leftover_wins(state)
  for _, key in ipairs { "win", "barwin", "sidewin" } do
    local win = state[key]
    if win and vim.api.nvim_win_is_valid(win) then
      pcall(vim.api.nvim_win_close, win, true)
    end
  end
end

-- open() reuses state.buf and state.terminals verbatim (`state.buf or
-- state.terminals[1].buf`), and a desync usually arrives together with a wiped
-- terminal buffer -- which would make the reopen throw "Invalid buffer id"
-- instead of the window error. Drop the dead ones so open() recreates them.
local function drop_dead_bufs(state)
  if state.buf and not vim.api.nvim_buf_is_valid(state.buf) then
    state.buf = nil
  end

  for _, key in ipairs { "sidebuf", "barbuf" } do
    if state[key] and not vim.api.nvim_buf_is_valid(state[key]) then
      state[key] = nil
    end
  end

  if state.terminals then
    for i = #state.terminals, 1, -1 do
      local buf = state.terminals[i].buf
      if buf and not vim.api.nvim_buf_is_valid(buf) then
        table.remove(state.terminals, i)
      end
    end

    if #state.terminals == 0 then
      state.terminals = nil
    end
  end
end

local function toggle()
  local state = floaterm_state()

  if not state then
    return vim.cmd.FloatermToggle()
  end

  -- Flag says open, the windows say otherwise: close whatever survived and
  -- clear the flag, so toggle() takes the open branch and rebuilds the float
  -- instead of closing windows that are already gone.
  if state.volt_set and not wins_intact(state) then
    stop_timer(state)
    close_leftover_wins(state)
    drop_dead_bufs(state)
    state.volt_set = false
  end

  local ok, err = pcall(require("floaterm").toggle)

  if not ok then
    -- A desync we did not anticipate. Tear the whole thing down so the NEXT
    -- press starts from a blank slate instead of repeating this error forever,
    -- and say so rather than failing silently. These are the same fields
    -- volt's own after_close hook clears in utils.switch_buf.
    stop_timer(state)
    close_leftover_wins(state)
    state.volt_set = false
    state.terminals = nil
    state.buf = nil
    state.sidebuf = nil
    state.barbuf = nil
    pcall(vim.api.nvim_del_augroup_by_name, "FloatermAu")

    vim.notify(
      "floaterm: reset stale state after " .. tostring(err) .. " -- press again to reopen",
      vim.log.levels.WARN
    )
  end
end

return {
  "nvzone/floaterm",
  dependencies = "nvzone/volt",
  cmd = "FloatermToggle",
  -- Same chord toggleterm used, in normal and terminal mode, so the muscle
  -- memory carries over. Mapping terminal mode shadows the built-in
  -- <C-\><C-n> escape -- toggleterm did that too (terminal_mappings
  -- defaults on), so this is not a regression. <Esc><Esc>, set up in
  -- mappings.term below, is the replacement; without it there is no way out
  -- of terminal mode and so no way to yank anything out of the terminal.
  keys = {
    {
      [[<C-\>]],
      -- The function, not <cmd>FloatermToggle<cr>: the command calls the
      -- plugin's toggle directly and would skip the reconciliation above.
      toggle,
      mode = { "n", "t" },
      desc = "Toggle floating terminal",
    },
  },
  config = function(_, opts)
    -- Order matters. volt/highlights.lua is a side-effecting module: it sets
    -- its groups when it is first required, which otherwise happens during
    -- the first open -- i.e. AFTER this function, clobbering our colours.
    -- Pull it in now so it generates its blacks once, then paint over them.
    -- Lua caches the module, so it never runs again and ours stay put.
    pcall(require, "volt.highlights")
    set_floaterm_hl()
    local group = vim.api.nvim_create_augroup("FloatermHl", { clear = true })
    vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = set_floaterm_hl })

    local layout = require("floaterm.layout")
    layout.sidebar[1].lines = sidebar_lines
    layout.bar[1].lines = bar_lines

    -- open() sets the sidebar's filetype as its last real step, after all
    -- three windows exist, and setting it fires FileType even when the value
    -- is unchanged, so this catches every open, whichever way it was called.
    vim.api.nvim_create_autocmd("FileType", {
      group = group,
      pattern = "FloatermSidebar",
      callback = function() vim.schedule(restyle) end,
    })
    vim.api.nvim_create_autocmd("WinEnter", { group = group, callback = restyle })
    -- floaterm resets the terminal window's winhl whenever it (re)opens one.
    local utils = require("floaterm.utils")
    local set_termwin_hl = utils.set_termwin_hl
    utils.set_termwin_hl = function()
      set_termwin_hl()
      restyle()
    end

    require("floaterm").setup(opts)
  end,
  opts = {
    -- Real borders, restyled after opening (see restyle above) into
    -- lazygit's rounded panels. false is upstream's flat look, whose fake
    -- top border was the dashed rule under the title bar.
    border = true,
    -- Percentages of the editor, not lines/columns. Bigger than the 60x70
    -- default because this is where test output and dev servers live.
    size = { h = 80, w = 85 },
    -- Called once per terminal buffer, from utils.switch_buf -- and crucially
    -- right AFTER volt has installed its own buffer-local maps on that same
    -- buffer. Same buffer, same lhs, later call wins, which is the only
    -- reason the <Esc>/q overrides below take effect at all.
    mappings = {
      term = function(buf)
        local map = function(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
        end

        -- Paste. Nothing in the stack does this for you: Ctrl-V is readline's
        -- quoted-insert so bash swallows it, and Ctrl-Shift-V never reaches
        -- the job. nvim_paste is the built-in path -- the same one a paste
        -- from the host terminal travels down -- and in terminal mode it
        -- forwards to the job, multi-line and bracketed paste included.
        -- Plain "+p can never work here: the buffer is the job's scrollback
        -- and is not modifiable.
        --
        -- Terminal mode only, deliberately. vim.paste routes both t and nt
        -- (normal mode in a terminal buffer) into nvim_put, but in nt there
        -- is no insertion path to the job and the buffer refuses the edit, so
        -- an n-mode binding would be a dead key. autoinsert is on, so the
        -- prompt is always reached in terminal mode anyway.
        local function paste()
          vim.api.nvim_paste(vim.fn.getreg("+"), true, -1)
        end

        map("t", "<C-v>", paste, "Paste from clipboard")
        map("t", "<C-S-v>", paste, "Paste from clipboard")

        -- Copying means leaving terminal mode first, selecting, then y -- and
        -- the built-in <C-\><C-n> cannot do the leaving. <C-\> is a COMPLETE
        -- t-mode mapping (the toggle above), so nvim resolves it the instant
        -- it is pressed and <C-n> never gets a look-in. Esc-Esc replaces it.
        -- A lone Esc still reaches the shell, just after timeoutlen; the Alt
        -- chords (Esc-f, Esc-b, Esc-.) are unaffected, because the follow-up
        -- key fails the mapping and nvim sends both through untouched.
        map("t", "<Esc><Esc>", [[<C-\><C-n>]], "Leave terminal mode")

        -- ...and once in normal mode, make it survivable. volt.mappings binds
        -- BOTH of these buffer-locally to tear the whole float down, which is
        -- why every select-and-yank attempt ended with the terminal gone
        -- instead of a full register. <C-\> already closes it, so nothing is
        -- lost: Esc returns to the prompt and q records macros again.
        map("n", "<Esc>", vim.cmd.startinsert, "Back to terminal mode")
        map("n", "q", "q", "Record macro")
      end,
    },
    -- The sidebar switches between these: <C-h> from the terminal opens it,
    -- number keys jump straight to one, `a` adds another, `e` renames.
    -- <C-j>/<C-k> cycle without opening the sidebar at all.
    terminals = {
      { name = "Terminal" },
      { name = "Server" },
      { name = "Tests" },
    },
  },
}
