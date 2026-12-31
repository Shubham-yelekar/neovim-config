-- Phosphor: a monochrome green colourscheme. Palette and rationale in
-- lua/shubu/phosphor.lua.
--
-- Syntax can't be told apart by hue, so it is told apart by brightness plus
-- the faces OpenMono Nerd actually ships (bold and italic are real fonts in
-- wezterm/font/, not synthesised):
--   keywords   bright + bold     the skeleton of the code
--   functions  bright
--   types      mint + italic
--   strings    pale
--   constants  glow
--   plain text fg
--   operators  muted             punctuation recedes
--   comments   dim + italic
-- Rust is the single exception to the one hue: errors and removed lines.
--
-- Normal has no background, deliberately: WezTerm paints the Phosphor
-- background (and the acrylic or image behind it), and nvim draws over it.
-- Floats get bg1 so they read as raised panels.

package.loaded["shubu.phosphor"] = nil -- pick up palette edits on :colorscheme
local p = require("shubu.phosphor")

vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end
vim.o.background = "dark"
vim.g.colors_name = "phosphor"

local NONE = "NONE"

local groups = {
  -- Editor --------------------------------------------------------------------
  Normal = { fg = p.fg, bg = NONE },
  NormalNC = { link = "Normal" },
  NormalFloat = { fg = p.fg, bg = p.bg1 },
  FloatBorder = { fg = p.dim, bg = p.bg1 },
  FloatTitle = { fg = p.glow, bg = p.bg1, bold = true },
  FloatFooter = { fg = p.muted, bg = p.bg1 },
  Cursor = { fg = p.bg, bg = p.glow },
  lCursor = { link = "Cursor" },
  CursorIM = { link = "Cursor" },
  TermCursor = { link = "Cursor" },
  CursorLine = { bg = p.bg1 },
  CursorColumn = { bg = p.bg1 },
  ColorColumn = { bg = p.bg1 },
  CursorLineNr = { fg = p.glow, bold = true },
  LineNr = { fg = p.dim },
  LineNrAbove = { link = "LineNr" },
  LineNrBelow = { link = "LineNr" },
  SignColumn = { bg = NONE },
  FoldColumn = { fg = p.dim },
  Folded = { fg = p.muted, bg = p.bg1, italic = true },
  WinSeparator = { fg = p.bg3 },
  VertSplit = { link = "WinSeparator" },
  EndOfBuffer = { fg = p.bg2 },
  NonText = { fg = p.bg3 },
  -- listchars dots (see core/options.lua): faint so they don't compete with code
  Whitespace = { fg = p.bg3 },
  SpecialKey = { fg = p.dim },
  Conceal = { fg = p.dim },
  Directory = { fg = p.bright },
  Title = { fg = p.white, bold = true },

  Visual = { bg = p.bg3 },
  VisualNOS = { link = "Visual" },
  Search = { fg = p.white, bg = p.bg3 },
  IncSearch = { fg = p.bg, bg = p.glow, bold = true },
  CurSearch = { link = "IncSearch" },
  Substitute = { link = "IncSearch" },
  MatchParen = { fg = p.white, bg = p.bg3, bold = true },
  QuickFixLine = { bg = p.bg2, bold = true },

  Pmenu = { fg = p.fg, bg = p.bg1 },
  PmenuSel = { fg = p.white, bg = p.bg3, bold = true },
  PmenuKind = { fg = p.muted, bg = p.bg1 },
  PmenuKindSel = { fg = p.glow, bg = p.bg3 },
  PmenuExtra = { fg = p.dim, bg = p.bg1 },
  PmenuExtraSel = { fg = p.muted, bg = p.bg3 },
  PmenuSbar = { bg = p.bg2 },
  PmenuThumb = { bg = p.dim },
  PmenuMatch = { fg = p.glow, bg = p.bg1, bold = true },
  PmenuMatchSel = { fg = p.white, bg = p.bg3, bold = true },
  WildMenu = { link = "PmenuSel" },

  StatusLine = { fg = p.fg, bg = p.bg1 },
  StatusLineNC = { fg = p.dim, bg = p.void },
  TabLine = { fg = p.dim, bg = p.void },
  TabLineFill = { bg = p.void },
  TabLineSel = { fg = p.bright, bg = p.bg2, bold = true },
  WinBar = { fg = p.muted },
  WinBarNC = { fg = p.dim },

  ModeMsg = { fg = p.bright, bold = true },
  MsgArea = { fg = p.fg },
  MoreMsg = { fg = p.bright },
  Question = { fg = p.bright },
  ErrorMsg = { fg = p.bg, bg = p.rust, bold = true },
  WarningMsg = { fg = p.pale },

  SpellBad = { undercurl = true, sp = p.glow },
  SpellCap = { undercurl = true, sp = p.muted },
  SpellLocal = { undercurl = true, sp = p.muted },
  SpellRare = { undercurl = true, sp = p.dim },

  -- Syntax --------------------------------------------------------------------
  Comment = { fg = p.dim, italic = true },

  Constant = { fg = p.glow },
  String = { fg = p.pale },
  Character = { fg = p.glow },
  Number = { fg = p.glow },
  Boolean = { fg = p.glow, bold = true },
  Float = { link = "Number" },

  Identifier = { fg = p.fg },
  Function = { fg = p.bright },

  Statement = { fg = p.bright, bold = true },
  Conditional = { link = "Statement" },
  Repeat = { link = "Statement" },
  Label = { fg = p.bright },
  Operator = { fg = p.muted },
  Keyword = { link = "Statement" },
  Exception = { link = "Statement" },

  PreProc = { fg = p.bright, italic = true },
  Include = { link = "PreProc" },
  Define = { link = "PreProc" },
  Macro = { fg = p.glow },
  PreCondit = { link = "PreProc" },

  Type = { fg = p.mint, italic = true },
  StorageClass = { fg = p.bright, bold = true },
  Structure = { link = "Type" },
  Typedef = { link = "Type" },

  Special = { fg = p.glow },
  SpecialChar = { fg = p.glow },
  Tag = { fg = p.bright },
  Delimiter = { fg = p.muted },
  SpecialComment = { fg = p.muted, italic = true },
  Debug = { fg = p.glow },

  Underlined = { underline = true },
  Ignore = { fg = p.bg3 },
  Error = { fg = p.bg, bg = p.rust, bold = true },
  Todo = { fg = p.bg, bg = p.bright, bold = true },

  Added = { fg = p.bright },
  Changed = { fg = p.muted },
  Removed = { fg = p.rust },

  DiffAdd = { bg = p.diff_add },
  DiffChange = { bg = p.diff_change },
  DiffText = { bg = p.diff_text, bold = true },
  DiffDelete = { fg = p.rust, bg = p.diff_delete },
  diffAdded = { link = "Added" },
  diffChanged = { link = "Changed" },
  diffRemoved = { link = "Removed" },

  -- Treesitter ----------------------------------------------------------------
  -- Most @ groups fall through to the legacy groups above by nvim's default
  -- links; these are the ones where that default lands on the wrong rung.
  ["@variable"] = { fg = p.fg },
  ["@variable.builtin"] = { fg = p.bright, italic = true },
  ["@variable.parameter"] = { fg = p.fg, italic = true },
  ["@variable.member"] = { fg = p.soft },
  ["@property"] = { fg = p.soft },
  ["@constant.builtin"] = { fg = p.glow, bold = true },
  ["@module"] = { fg = p.mint },
  ["@constructor"] = { fg = p.bright },
  ["@function.builtin"] = { fg = p.bright, italic = true },
  ["@keyword.return"] = { fg = p.white, bold = true },
  ["@keyword.function"] = { link = "Statement" },
  ["@type.builtin"] = { fg = p.mint, italic = true },
  ["@punctuation"] = { fg = p.muted },
  ["@punctuation.bracket"] = { fg = p.muted },
  ["@punctuation.delimiter"] = { fg = p.muted },
  ["@punctuation.special"] = { fg = p.glow },
  ["@string.escape"] = { fg = p.white },
  ["@string.special.url"] = { fg = p.pale, underline = true },
  ["@tag"] = { fg = p.bright },
  ["@tag.builtin"] = { fg = p.bright },
  ["@tag.attribute"] = { fg = p.muted, italic = true },
  ["@tag.delimiter"] = { fg = p.dim },
  ["@comment.todo"] = { link = "Todo" },
  ["@comment.error"] = { link = "Error" },
  ["@comment.warning"] = { fg = p.bg, bg = p.pale, bold = true },
  ["@comment.note"] = { fg = p.bg, bg = p.muted, bold = true },

  ["@markup.heading"] = { fg = p.white, bold = true },
  ["@markup.strong"] = { bold = true },
  ["@markup.italic"] = { italic = true },
  ["@markup.strikethrough"] = { strikethrough = true },
  ["@markup.underline"] = { underline = true },
  ["@markup.quote"] = { fg = p.muted, italic = true },
  ["@markup.raw"] = { fg = p.pale },
  ["@markup.link"] = { fg = p.bright },
  ["@markup.link.url"] = { fg = p.pale, underline = true },
  ["@markup.list"] = { fg = p.muted },
  ["@markup.list.checked"] = { fg = p.bright },
  ["@markup.list.unchecked"] = { fg = p.dim },

  ["@lsp.type.comment"] = {}, -- let treesitter's comment groups win
  ["@lsp.mod.deprecated"] = { strikethrough = true },

  -- Diagnostics ---------------------------------------------------------------
  -- Error is the inverted tag in the sign column, the same move as ERROR in a
  -- log tail, on rust, the scheme's one warm hue. Everything else steps down
  -- the brightness scale.
  DiagnosticError = { fg = p.rust, bold = true },
  DiagnosticWarn = { fg = p.pale },
  DiagnosticInfo = { fg = p.fg },
  DiagnosticHint = { fg = p.muted },
  DiagnosticOk = { fg = p.bright },
  DiagnosticSignError = { fg = p.bg, bg = p.rust, bold = true },
  DiagnosticSignWarn = { fg = p.pale },
  DiagnosticSignInfo = { fg = p.fg },
  DiagnosticSignHint = { fg = p.muted },
  DiagnosticVirtualTextError = { fg = p.rust, bg = p.diff_delete },
  DiagnosticVirtualTextWarn = { fg = p.pale, bg = p.bg1 },
  DiagnosticVirtualTextInfo = { fg = p.muted, bg = p.bg1 },
  DiagnosticVirtualTextHint = { fg = p.dim, bg = p.bg1 },
  DiagnosticUnderlineError = { undercurl = true, sp = p.rust },
  DiagnosticUnderlineWarn = { undercurl = true, sp = p.pale },
  DiagnosticUnderlineInfo = { undercurl = true, sp = p.muted },
  DiagnosticUnderlineHint = { undercurl = true, sp = p.dim },
  DiagnosticUnnecessary = { fg = p.dim },
  DiagnosticDeprecated = { strikethrough = true },

  LspReferenceText = { bg = p.bg2 },
  LspReferenceRead = { bg = p.bg2 },
  LspReferenceWrite = { bg = p.bg2, underline = true },
  LspInlayHint = { fg = p.dim, italic = true },
  LspSignatureActiveParameter = { fg = p.white, bold = true, underline = true },
  LspInfoBorder = { link = "FloatBorder" },

  -- Plugins -------------------------------------------------------------------
  -- gitsigns
  GitSignsAdd = { fg = p.bright },
  GitSignsChange = { fg = p.muted },
  GitSignsDelete = { fg = p.rust },

  -- telescope
  TelescopeNormal = { link = "NormalFloat" },
  TelescopeBorder = { link = "FloatBorder" },
  TelescopeTitle = { fg = p.bg, bg = p.bright, bold = true },
  TelescopePromptPrefix = { fg = p.bright },
  TelescopeSelection = { fg = p.white, bg = p.bg3, bold = true },
  TelescopeSelectionCaret = { fg = p.glow, bg = p.bg3 },
  TelescopeMatching = { fg = p.glow, bold = true },
  TelescopeMultiSelection = { fg = p.pale },

  -- nvim-tree
  NvimTreeNormal = { fg = p.fg },
  NvimTreeNormalNC = { link = "NvimTreeNormal" },
  NvimTreeRootFolder = { fg = p.glow, bold = true },
  NvimTreeFolderName = { fg = p.fg },
  NvimTreeOpenedFolderName = { fg = p.bright, bold = true },
  NvimTreeEmptyFolderName = { fg = p.dim },
  NvimTreeFolderIcon = { fg = p.muted },
  NvimTreeIndentMarker = { fg = p.bg3 },
  NvimTreeSpecialFile = { fg = p.glow, underline = true },
  NvimTreeExecFile = { fg = p.bright, bold = true },
  NvimTreeImageFile = { fg = p.soft },
  NvimTreeGitDirty = { fg = p.pale },
  NvimTreeGitStaged = { fg = p.bright },
  NvimTreeGitNew = { fg = p.bright },
  NvimTreeGitDeleted = { fg = p.rust },
  NvimTreeGitIgnored = { fg = p.dim },
  NvimTreeWinSeparator = { link = "WinSeparator" },
  NvimTreeCursorLine = { bg = p.bg1 },

  -- web-devicons, once color_icons is off (plugins/init.lua)
  DevIconDefault = { fg = p.muted },

  -- nvim-cmp
  CmpItemAbbr = { fg = p.fg },
  CmpItemAbbrMatch = { fg = p.glow, bold = true },
  CmpItemAbbrMatchFuzzy = { fg = p.bright },
  CmpItemAbbrDeprecated = { fg = p.dim, strikethrough = true },
  CmpItemKind = { fg = p.muted },
  CmpItemMenu = { fg = p.dim, italic = true },

  -- which-key
  WhichKey = { fg = p.glow },
  WhichKeyGroup = { fg = p.bright },
  WhichKeyDesc = { fg = p.fg },
  WhichKeySeparator = { fg = p.dim },
  WhichKeyNormal = { link = "NormalFloat" },
  WhichKeyBorder = { link = "FloatBorder" },
  WhichKeyTitle = { link = "FloatTitle" },
  WhichKeyIcon = { fg = p.muted },

  -- indent-blankline
  IblIndent = { fg = p.bg2 },
  IblWhitespace = { fg = p.bg2 },
  IblScope = { fg = p.dim },

  -- alpha (greet.lua)
  AlphaHeader = { fg = p.bright },
  AlphaButtons = { fg = p.fg },
  AlphaShortcut = { fg = p.glow, bold = true },
  AlphaFooter = { fg = p.dim, italic = true },

  -- lazy / mason
  LazyNormal = { link = "NormalFloat" },
  LazyH1 = { fg = p.bg, bg = p.bright, bold = true },
  LazyButton = { fg = p.fg, bg = p.bg2 },
  LazyButtonActive = { fg = p.bg, bg = p.glow, bold = true },
  LazySpecial = { fg = p.glow },
  LazyProgressDone = { fg = p.bright },
  LazyProgressTodo = { fg = p.bg3 },
  MasonNormal = { link = "NormalFloat" },
  MasonHeader = { fg = p.bg, bg = p.bright, bold = true },
  MasonHighlight = { fg = p.bright },
  MasonHighlightBlock = { fg = p.bg, bg = p.bright },
  MasonHighlightBlockBold = { fg = p.bg, bg = p.bright, bold = true },
  MasonMuted = { fg = p.dim },
  MasonMutedBlock = { fg = p.fg, bg = p.bg2 },

  -- trouble
  TroubleNormal = { fg = p.fg },
  TroubleNormalNC = { link = "TroubleNormal" },
  TroubleText = { fg = p.fg },
  TroubleCount = { fg = p.bg, bg = p.muted, bold = true },

  -- todo-comments derives its own from the Diagnostic groups above.

  -- flash / leap-style labels, harmless if neither is installed
  FlashLabel = { fg = p.bg, bg = p.glow, bold = true },
}

for name, spec in pairs(groups) do
  vim.api.nvim_set_hl(0, name, spec)
end

-- :terminal and floaterm get the same 16 colours WezTerm uses, so a shell
-- inside nvim looks like a shell outside it.
local ansi = {
  p.bg2, p.rust, p.fg, p.pale, "#45b571", "#6fe39a", p.mint, p.soft,
  p.dim, p.rust_bright, p.bright, p.glow, p.fg, p.pale, p.glow, p.white,
}
for i, hex in ipairs(ansi) do
  vim.g["terminal_color_" .. (i - 1)] = hex
end
