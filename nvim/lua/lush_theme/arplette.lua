local lush = require('lush')
local hsl = lush.hsl

-- Base colors
local text = hsl(0, 0, 100)
local background = hsl(0, 0, 10)
local background2 = hsl(0, 0, 13)
local background3 = hsl(0, 0, 20)
local background4 = hsl(0, 0, 27)

-- Accent colors
local red = hsl(0, 100, 60)
local orange = hsl(24, 99, 56)
local yellow = hsl(54, 78, 68)
local green = hsl(86, 100, 59)
local teal = hsl(180, 100, 50)
local purple = hsl(300, 100, 40)
local brightYellow = hsl(60, 100, 50)
local mint = hsl(161, 81, 57)

local lightOrange = hsl(24, 100, 93)
local lightGreen = hsl(86, 100, 93)
local lightMint = hsl(161, 100, 93)
local pink = hsl(300, 100, 80)

-- Gray scale
local gray1 = hsl(225, 10, 40)
local gray2 = hsl(227, 12, 56)
local gray3 = hsl(228, 15, 65)
local gray4 = hsl(230, 19, 74)
local gray5 = hsl(231, 24, 81)

---@diagnostic disable: undefined-global
local theme = lush(function(injected_functions)
  local sym = injected_functions.sym
  return {
    Normal { bg = background, fg = text },
    Cursor { fg = Normal.fg.darken(50), bg=Normal.bg.darken(50) },

    ColorColumn    { bg = background3 },
    Conceal        { fg = gray2 },
    CursorIM       { fg = background, bg = hsl(225, 17, 69) },
    CursorColumn   { bg = background2 },
    CursorLine     { bg = hsl(0, 0, 15) },
    Directory      { Normal },
    ErrorMsg       { fg = red, gui = "bold,italic" },
    VertSplit      { fg = background3, bg = background },
    LineNr         { fg = background4 },
    LineNrAbove    { LineNr },
    LineNrBelow    { LineNr },
    CursorLineNr   { fg = gray5 },
    ModeMsg        { fg = text, gui = "bold" },
    MoreMsg        { fg = teal },
    NormalFloat    { fg = text, bg = background2 },
    FloatBorder    { fg = gray1, bg = background2 },
    FloatTitle     { fg = Normal.fg },
    NormalNC       { fg = text, bg = background },
    Question       { fg = teal },
    Search         { bg = green.darken(70) },
    SpellBad       { gui="undercurl", sp = red },
    StatusLine     { fg = text, bg = background2 },
    StatusLineNC   { fg = background4, bg = background2 },
    Title          { fg = teal, gui = "bold" },
    Visual         { gui = "bold", bg = background4 },
    VisualNOS      { gui = "bold", bg = background4 },
    Whitespace     { fg = Normal.fg.darken(50) },

    Comment        { fg = brightYellow },
    Constant       { fg = purple },
    String         { fg = yellow },
    Character      { fg = teal },
    Number         { fg = purple },
    Identifier     { fg = text },
    Function       { fg = text },
    Operator       { fg = text },
    Keyword        { fg = red },
    Include        { Keyword },
    Type           { fg = teal, gui = "bold" },
    Special        {},
    Delimiter      { fg = Normal.fg.darken(50) },

    DiagnosticUnderlineError   { gui = "underline", sp = red },
    DiagnosticUnderlineWarn    { gui = "underline", sp = brightYellow },
    DiagnosticUnnecessary { DiagnosticUnderlineWarn },

    BufferLineCloseButton { fg = Normal.fg },
    BufferLineTab { fg = Normal.fg },
    BufferLineBufferVisible { fg = Normal.fg },
    BufferLineBuffer { fg = Normal.fg },
    BufferLineInfoVisible { fg = Normal.fg },
    BufferLineHintSelected { fg = green, bg = background4, gui = "underline" },
    BufferLineHint { fg = Normal.fg },
    BufferLineHintVisible { fg = Normal.fg },
    BufferLineWarning { fg = Normal.fg },
    BufferLineWarningVisible { fg = Normal.fg },
    BufferLineInfo { fg = Normal.fg },
    BufferLineFill { fg = Normal.fg },
    BufferLineError { fg = Normal.fg },
    BufferLineNumbers { fg = Normal.fg },
    BufferLineBackground { fg = Normal.fg },
    BufferLineTruncMarker { fg = Normal.fg },
    BufferLineTabSelected { bg = background4, gui = "" },

    -- tree-sitter
    sym"@constant" { Identifier },
    sym"@string" { String },
    sym"@function" { Function },
    sym"@function.builtin" { Function },
    sym"@function.macro" { Function },
    sym"@parameter" { Normal },
    sym"@operator" { Operator },
    sym"@keyword" { Keyword },
    sym"@keyword.conditional.ternary" { Operator },
    sym"@variable" { Normal },
    sym"@variable.member" {  Identifier },
    sym"@type" { Type },
    sym"@type.definition" { Type },
    sym"@type.builtin" { Type },

    -- lsp semantic
    declareFunction { Function, fg = green, bg = green.darken(80) },
    declareType { Type, fg = teal, bg = teal.darken(80) },
    declareVariable { Identifier, fg = mint, bg = mint.darken(80) },

    sym"@lsp.typemod.function.declaration" { declareFunction },
    sym"@lsp.typemod.type.declaration" { declareType },
    sym"@lsp.typemod.namespace.declaration" { declareType },
    sym"@lsp.typemod.interface.declaration.typescript" { declareType },
    sym"@lsp.typemod.parameter.declaration" { declareVariable },
    sym"@lsp.typemod.variable.declaration" { declareVariable },

    -- typescript
    sym"@tag.delimiter.tsx" { Delimiter },
    sym"@tag.builtin.tsx" { Type },

    MiniIconsBlue  { fg = teal },
    MiniIconsPurple { fg = purple },
    MiniIconsYellow { fg = brightYellow },
    MiniIconsRed { fg = red },
    MiniIconsOrange { fg = orange },
    MiniIconsGrey  { fg = gray1 },
    MiniIconsGreen { fg = green },
    MiniIconsCyan { fg = teal },
    MiniIconsAzure { fg = teal },
}
end)

return theme
