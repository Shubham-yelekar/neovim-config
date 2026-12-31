-- Miasma on Phosphor, the default (lua/shubu/lazy.lua). xero/miasma.nvim's
-- earthy foregrounds drawn over Phosphor's background ramp
-- (lua/shubu/phosphor.lua), so raised panels keep stepping up off the base
-- instead of sinking below it as miasma's do.
--
--   :colorscheme miasma-phosphor        green panels, exactly Phosphor's ramp
--   :colorscheme miasma-phosphor-warm   same luminance, warm-tinted panels
--   :colorscheme phosphor               the all-green original
--
-- Changes from upstream miasma, all because our base is darker than #222222:
--   string  #685742 -> #ccac88   was 2.5:1 on bg1, now 8:1; the text inside
--                                quotes is often what you are looking for
--   comment #666666 -> #6d6d6d   was 3.0:1 on bg1, now 3.3:1
--   glow    #e4c47a -> #ebd49d   miasma's terminal selection colour (extras/),
--                                used as the top of the scale: cursor, matches
-- lualine, bufferline and floaterm read shubu.phosphor directly, so they stay
-- green under this scheme.

local warm = vim.g.miasma_phosphor_warm

local ph = (function()
  package.loaded["shubu.phosphor"] = nil
  return require("shubu.phosphor")
end)()

local p = {
  -- backgrounds: Phosphor's ramp, or the same luminance tinted warm
  void = warm and "#060604" or ph.void,
  bg   = warm and "#0a0a07" or ph.bg,
  bg1  = warm and "#201c0f" or ph.bg1,
  bg2  = warm and "#2d2715" or ph.bg2,
  bg3  = warm and "#40381f" or ph.bg3,

  -- foregrounds: miasma's hues, each lifted one notch (+15% contrast, same
  -- hue and saturation) so code reads brighter on our near-black. Upstream:
  -- fg #d7c483, fg2 #c2c2b0, green #5f875f, olive #78824b, orange #bb7744,
  -- gold #c9a554. The quiet tones (comment, muted) and rust are not lifted.
  fg      = "#e1d2a1", -- text, identifiers (13.2:1)
  fg2     = "#d0d0c1", -- miasma's terminal foreground, a cooler secondary text
  comment = "#6d6d6d",
  string  = "#ccac88", -- 9.3:1
  green   = "#679367", -- keywords, search
  olive   = "#828d51", -- functions, types, numbers
  orange  = "#c28456", -- constants, specials
  rust    = "#b36d43", -- errors, titles
  gold    = "#d1b36e", -- declarations, component tags
  glow    = "#ebd49d", -- top of the scale: cursor, matches
  link    = "#468746",
  -- borrowed from Phosphor's hierarchy, not upstream miasma:
  muted   = "#847a52", -- 4.6:1: attributes and punctuation recede, values read
  sage    = "#9bb89b", -- green at 9.2:1: html tags stand out of the markup
  sage_hi = "#b5cbb5", -- green at 11.5:1: return, the top of the keyword scale
}

-- Mix fg into bg: tinted backgrounds for diffs and virtual text.
local function blend(fg, bg, alpha)
  local function ch(hex, i) return tonumber(hex:sub(i, i + 1), 16) end
  local out = "#"
  for _, i in ipairs({ 2, 4, 6 }) do
    out = out .. string.format("%02x", math.floor(ch(fg, i) * alpha + ch(bg, i) * (1 - alpha) + 0.5))
  end
  return out
end

vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end
vim.o.background = "dark"
vim.g.colors_name = "miasma-phosphor"

local NONE = "NONE"

local groups = {
  -- Editor --------------------------------------------------------------------
  Normal = { fg = p.fg, bg = NONE },
  NormalNC = { link = "Normal" },
  NormalFloat = { fg = p.fg, bg = p.bg1 },
  FloatBorder = { fg = p.comment, bg = p.bg1 },
  FloatTitle = { fg = p.gold, bg = p.bg1, bold = true },
  FloatFooter = { fg = p.comment, bg = p.bg1 },
  Cursor = { fg = p.bg, bg = p.glow },
  lCursor = { link = "Cursor" },
  CursorIM = { link = "Cursor" },
  TermCursor = { link = "Cursor" },
  CursorLine = { bg = p.bg1 },
  CursorColumn = { bg = p.bg1 },
  ColorColumn = { bg = p.bg1 },
  CursorLineNr = { fg = p.olive, bold = true },
  LineNr = { fg = p.comment },
  LineNrAbove = { link = "LineNr" },
  LineNrBelow = { link = "LineNr" },
  SignColumn = { bg = NONE },
  FoldColumn = { fg = p.comment },
  Folded = { fg = p.comment, bg = p.bg1, italic = true },
  WinSeparator = { fg = p.bg3 },
  VertSplit = { link = "WinSeparator" },
  EndOfBuffer = { fg = p.bg2 },
  NonText = { fg = p.bg3 },
  Whitespace = { fg = p.bg3 },
  SpecialKey = { fg = p.fg },
  Conceal = { fg = p.comment },
  Directory = { fg = p.olive },
  Title = { fg = p.rust, bold = true },

  Visual = { bg = p.bg3 },
  VisualNOS = { link = "Visual" },
  Search = { fg = p.bg, bg = p.green },
  IncSearch = { fg = p.bg, bg = p.orange, bold = true },
  CurSearch = { link = "IncSearch" },
  Substitute = { link = "Search" },
  MatchParen = { fg = p.glow, bg = p.bg3, bold = true },
  QuickFixLine = { bg = p.bg2, bold = true },

  Pmenu = { fg = p.fg, bg = p.bg1 },
  PmenuSel = { fg = p.bg, bg = p.olive, bold = true },
  PmenuKind = { fg = p.green, bg = p.bg1 },
  PmenuKindSel = { fg = p.bg, bg = p.olive },
  PmenuExtra = { fg = p.comment, bg = p.bg1 },
  PmenuExtraSel = { fg = p.bg, bg = p.olive },
  PmenuSbar = { bg = p.bg2 },
  PmenuThumb = { bg = p.comment },
  PmenuMatch = { fg = p.glow, bg = p.bg1, bold = true },
  PmenuMatchSel = { fg = p.bg, bg = p.olive, bold = true },
  WildMenu = { fg = p.bg, bg = p.gold },

  StatusLine = { fg = p.fg, bg = p.bg1 },
  StatusLineNC = { fg = p.comment, bg = p.void },
  TabLine = { fg = p.comment, bg = p.void },
  TabLineFill = { bg = p.void },
  TabLineSel = { fg = p.gold, bg = p.bg2, bold = true },
  WinBar = { fg = p.fg2 },
  WinBarNC = { fg = p.comment },

  ModeMsg = { fg = p.green, bold = true },
  MsgArea = { fg = p.fg },
  MoreMsg = { fg = p.green },
  Question = { fg = p.green },
  ErrorMsg = { fg = p.rust, bold = true },
  WarningMsg = { fg = p.gold },

  SpellBad = { undercurl = true, sp = p.rust },
  SpellCap = { undercurl = true, sp = p.gold },
  SpellLocal = { undercurl = true, sp = p.olive },
  SpellRare = { undercurl = true, sp = p.comment },

  -- Syntax --------------------------------------------------------------------
  Comment = { fg = p.comment, italic = true },

  Constant = { fg = p.orange },
  String = { fg = p.string },
  Character = { fg = p.orange },
  Number = { fg = p.olive },
  Boolean = { fg = p.olive, bold = true },
  Float = { link = "Number" },

  Identifier = { fg = p.fg },
  Function = { fg = p.olive },

  Statement = { fg = p.green, bold = true },
  Conditional = { link = "Statement" },
  Repeat = { link = "Statement" },
  Label = { fg = p.green },
  Operator = { fg = p.muted },
  Keyword = { fg = p.green },
  Exception = { link = "Statement" },

  PreProc = { fg = p.green, italic = true },
  Include = { link = "PreProc" },
  Define = { link = "PreProc" },
  Macro = { fg = p.orange },
  PreCondit = { link = "PreProc" },

  Type = { fg = p.olive, bold = true },
  StorageClass = { fg = p.green, bold = true },
  Structure = { link = "Type" },
  Typedef = { link = "Type" },

  Special = { fg = p.orange },
  SpecialChar = { fg = p.orange },
  Tag = { fg = p.sage },
  Delimiter = { fg = p.muted },
  SpecialComment = { fg = p.comment, bold = true },
  Debug = { fg = p.orange },

  Underlined = { underline = true },
  Ignore = { fg = p.bg3 },
  Error = { fg = p.fg2, bg = p.rust, bold = true },
  Todo = { fg = p.fg, bold = true, underline = true },

  Added = { fg = p.green },
  Changed = { fg = p.string },
  Removed = { fg = p.rust },

  DiffAdd = { bg = blend(p.green, p.bg, 0.22) },
  DiffChange = { bg = blend(p.string, p.bg, 0.18) },
  DiffText = { bg = blend(p.gold, p.bg, 0.30), bold = true },
  DiffDelete = { fg = p.rust, bg = blend(p.rust, p.bg, 0.15) },
  diffAdded = { link = "Added" },
  diffChanged = { link = "Changed" },
  diffRemoved = { link = "Removed" },

  -- Treesitter ----------------------------------------------------------------
  ["@variable"] = { fg = p.fg },
  ["@variable.builtin"] = { fg = p.orange, italic = true },
  ["@variable.parameter"] = { fg = p.fg2, italic = true },
  ["@variable.member"] = { fg = p.fg2 },
  ["@property"] = { fg = p.fg2 },
  ["@constant.builtin"] = { fg = p.orange, bold = true },
  ["@module"] = { fg = p.gold },
  ["@constructor"] = { fg = p.olive },
  -- Declarations are the landmarks: gold + bold. Calls stay olive, so a
  -- definition reads apart from its uses (and from the green keywords).
  ["@function"] = { fg = p.gold, bold = true },
  ["@function.call"] = { fg = p.olive },
  ["@function.method"] = { fg = p.gold, bold = true },
  ["@function.method.call"] = { fg = p.olive },
  ["@function.builtin"] = { fg = p.olive, italic = true },
  ["@keyword.return"] = { fg = p.sage_hi, bold = true },
  ["@keyword.function"] = { link = "Statement" },
  ["@type.builtin"] = { fg = p.olive, italic = true },
  -- Punctuation recedes to muted, as in Phosphor, so the code skims by its words.
  ["@punctuation"] = { fg = p.muted },
  ["@punctuation.bracket"] = { fg = p.muted },
  ["@punctuation.delimiter"] = { fg = p.muted },
  ["@punctuation.special"] = { fg = p.orange },
  ["@string.escape"] = { fg = p.orange },
  ["@string.special.url"] = { fg = p.link, underline = true },
  ["@tag"] = { fg = p.gold }, -- <Chip>: components are the declared functions
  ["@tag.builtin"] = { fg = p.sage }, -- <button>
  ["@tag.attribute"] = { fg = p.muted, italic = true },
  ["@tag.delimiter"] = { fg = p.comment },
  ["@comment.todo"] = { link = "Todo" },
  ["@comment.error"] = { fg = p.bg, bg = p.rust, bold = true },
  ["@comment.warning"] = { fg = p.bg, bg = p.gold, bold = true },
  ["@comment.note"] = { fg = p.bg, bg = p.green, bold = true },

  ["@markup.heading"] = { fg = p.rust, bold = true },
  ["@markup.strong"] = { bold = true },
  ["@markup.italic"] = { italic = true },
  ["@markup.strikethrough"] = { strikethrough = true },
  ["@markup.underline"] = { underline = true },
  ["@markup.quote"] = { fg = p.comment, italic = true },
  ["@markup.raw"] = { fg = p.string },
  ["@markup.link"] = { fg = p.green },
  ["@markup.link.url"] = { fg = p.link, underline = true },
  ["@markup.list"] = { fg = p.orange },
  ["@markup.list.checked"] = { fg = p.green },
  ["@markup.list.unchecked"] = { fg = p.comment },

  ["@lsp.type.comment"] = {},
  -- The LSP tags calls and declarations alike as "function"; clear that so
  -- treesitter's @function / @function.call split shows, and re-add the
  -- declaration, which the LSP knows even where treesitter can't tell.
  ["@lsp.type.function"] = {},
  ["@lsp.type.method"] = {},
  ["@lsp.typemod.function.declaration"] = { fg = p.gold, bold = true },
  ["@lsp.typemod.method.declaration"] = { fg = p.gold, bold = true },
  ["@lsp.mod.deprecated"] = { strikethrough = true },

  -- Diagnostics ---------------------------------------------------------------
  -- miasma's warn is its dark brown; the lifted string brown reads on panels.
  DiagnosticError = { fg = p.rust },
  DiagnosticWarn = { fg = p.string },
  DiagnosticInfo = { fg = p.green },
  DiagnosticHint = { fg = p.olive },
  DiagnosticOk = { fg = p.olive },
  DiagnosticSignError = { fg = p.rust },
  DiagnosticSignWarn = { fg = p.string },
  DiagnosticSignInfo = { fg = p.olive },
  DiagnosticSignHint = { fg = p.green },
  DiagnosticVirtualTextError = { fg = p.rust, bg = blend(p.rust, p.bg, 0.10) },
  DiagnosticVirtualTextWarn = { fg = p.string, bg = blend(p.string, p.bg, 0.10) },
  DiagnosticVirtualTextInfo = { fg = p.olive, bg = p.bg1 },
  DiagnosticVirtualTextHint = { fg = p.olive, bg = p.bg1 },
  DiagnosticUnderlineError = { undercurl = true, sp = p.rust },
  DiagnosticUnderlineWarn = { undercurl = true, sp = p.string },
  DiagnosticUnderlineInfo = { undercurl = true, sp = p.green },
  DiagnosticUnderlineHint = { undercurl = true, sp = p.olive },
  DiagnosticUnnecessary = { fg = p.comment, underline = true },
  DiagnosticDeprecated = { strikethrough = true, sp = p.string },

  LspReferenceText = { bg = p.bg2 },
  LspReferenceRead = { bg = p.bg2 },
  LspReferenceWrite = { bg = p.bg2, underline = true },
  LspInlayHint = { fg = p.comment, italic = true },
  LspSignatureActiveParameter = { fg = p.glow, bold = true, underline = true },
  LspInfoBorder = { link = "FloatBorder" },

  -- Plugins -------------------------------------------------------------------
  GitSignsAdd = { fg = p.green },
  GitSignsChange = { fg = p.string },
  GitSignsDelete = { fg = p.rust },

  TelescopeNormal = { link = "NormalFloat" },
  TelescopeBorder = { link = "FloatBorder" },
  TelescopeTitle = { fg = p.bg, bg = p.olive, bold = true },
  TelescopePromptPrefix = { fg = p.green },
  TelescopeSelection = { fg = p.glow, bg = p.bg3, bold = true },
  TelescopeSelectionCaret = { fg = p.orange, bg = p.bg3 },
  TelescopeMatching = { fg = p.gold, bold = true },
  TelescopeMultiSelection = { fg = p.orange },

  NvimTreeNormal = { fg = p.fg },
  NvimTreeNormalNC = { link = "NvimTreeNormal" },
  NvimTreeRootFolder = { fg = p.rust, bold = true },
  NvimTreeFolderName = { fg = p.olive },
  NvimTreeOpenedFolderName = { fg = p.olive, bold = true },
  NvimTreeEmptyFolderName = { fg = p.comment },
  NvimTreeFolderIcon = { fg = p.olive },
  NvimTreeIndentMarker = { fg = p.bg3 },
  NvimTreeSpecialFile = { fg = p.gold, underline = true },
  NvimTreeExecFile = { fg = p.green, bold = true },
  NvimTreeImageFile = { fg = p.orange },
  NvimTreeGitDirty = { fg = p.string },
  NvimTreeGitStaged = { fg = p.green },
  NvimTreeGitNew = { fg = p.green },
  NvimTreeGitDeleted = { fg = p.rust },
  NvimTreeGitIgnored = { fg = p.comment },
  NvimTreeWinSeparator = { link = "WinSeparator" },
  NvimTreeCursorLine = { bg = p.bg1 },

  DevIconDefault = { fg = p.olive },

  CmpItemAbbr = { fg = p.fg },
  CmpItemAbbrMatch = { fg = p.gold, bold = true },
  CmpItemAbbrMatchFuzzy = { fg = p.gold },
  CmpItemAbbrDeprecated = { fg = p.comment, strikethrough = true },
  CmpItemKind = { fg = p.green },
  CmpItemMenu = { fg = p.comment, italic = true },

  WhichKey = { fg = p.orange },
  WhichKeyGroup = { fg = p.green },
  WhichKeyDesc = { fg = p.fg },
  WhichKeySeparator = { fg = p.comment },
  WhichKeyNormal = { link = "NormalFloat" },
  WhichKeyBorder = { link = "FloatBorder" },
  WhichKeyTitle = { link = "FloatTitle" },
  WhichKeyIcon = { fg = p.olive },

  IblIndent = { fg = p.bg2 },
  IblWhitespace = { fg = p.bg2 },
  IblScope = { fg = p.comment },

  AlphaHeader = { fg = p.olive },
  AlphaButtons = { fg = p.fg },
  AlphaShortcut = { fg = p.orange, bold = true },
  AlphaFooter = { fg = p.comment, italic = true },

  LazyNormal = { link = "NormalFloat" },
  LazyH1 = { fg = p.bg, bg = p.olive, bold = true },
  LazyButton = { fg = p.fg, bg = p.bg2 },
  LazyButtonActive = { fg = p.bg, bg = p.gold, bold = true },
  LazySpecial = { fg = p.orange },
  LazyProgressDone = { fg = p.green },
  LazyProgressTodo = { fg = p.bg3 },
  MasonNormal = { link = "NormalFloat" },
  MasonHeader = { fg = p.bg, bg = p.olive, bold = true },
  MasonHighlight = { fg = p.green },
  MasonHighlightBlock = { fg = p.bg, bg = p.green },
  MasonHighlightBlockBold = { fg = p.bg, bg = p.green, bold = true },
  MasonMuted = { fg = p.comment },
  MasonMutedBlock = { fg = p.fg, bg = p.bg2 },

  TroubleNormal = { fg = p.fg },
  TroubleNormalNC = { link = "TroubleNormal" },
  TroubleText = { fg = p.fg },
  TroubleCount = { fg = p.bg, bg = p.olive, bold = true },

  FlashLabel = { fg = p.bg, bg = p.orange, bold = true },
}

for name, spec in pairs(groups) do
  vim.api.nvim_set_hl(0, name, spec)
end

-- :terminal and floaterm: miasma's 16 (extras/miasma.toml), black lifted to
-- bg2 so it shows on our darker base.
local ansi = {
  p.bg2, "#685742", p.green, p.rust, p.olive, p.orange, p.gold, p.fg,
  "#666666", p.string, p.green, p.rust, p.olive, p.orange, p.gold, p.glow,
}
for i, hex in ipairs(ansi) do
  vim.g["terminal_color_" .. (i - 1)] = hex
end
