--- Dynamic highlight generator that harmonizes UI and plugin groups with the active colorscheme palette.

local M = {}

--- Convert a hexadecimal RGB color string into integer channels.
---@param hex string Hexadecimal color string (e.g. `"#1e1e2e"`).
---@return integer r Red channel in `[0, 255]`.
---@return integer g Green channel in `[0, 255]`.
---@return integer b Blue channel in `[0, 255]`.
M.hex_to_rgb = function(hex)
	hex = ("%06X"):format(tonumber(hex:gsub("#", ""), 16))

	local r = tonumber(hex:sub(1, 2), 16)
	local g = tonumber(hex:sub(3, 4), 16)
	local b = tonumber(hex:sub(5, 6), 16)

	return r, g, b
end

--- Convert integer RGB channels into an uppercase hexadecimal color string.
---@param r integer Red channel in `[0, 255]`.
---@param g integer Green channel in `[0, 255]`.
---@param b integer Blue channel in `[0, 255]`.
---@return string hex Formatted `#RRGGBB` string.
M.rgb_to_hex = function(r, g, b)
	return ("#%02X%02X%02X"):format(math.floor(r + 0.5), math.floor(g + 0.5), math.floor(b + 0.5))
end

--- Linearly interpolate between two hexadecimal RGB colors.
---@param a string Starting hexadecimal color.
---@param b string Ending hexadecimal color.
---@param t number Interpolation factor (clamped per channel to `[0, 255]`).
---@return string mixed Interpolated `#RRGGBB` color string.
M.mix = function(a, b, t)
	local ra, ga, ba = M.hex_to_rgb(a)
	local rb, gb, bb = M.hex_to_rgb(b)

	local rm = math.min(math.max((1 - t) * ra + t * rb, 0), 255)
	local gm = math.min(math.max((1 - t) * ga + t * gb, 0), 255)
	local bm = math.min(math.max((1 - t) * ba + t * bb, 0), 255)

	return M.rgb_to_hex(rm, gm, bm)
end

--- Apply unified custom highlight groups derived from a scheme's palette.
---
--- Side effects: Mutates global Neovim highlight groups via `vim.api.nvim_set_hl`.
---@param scheme SchemeSpec Active colorscheme specification containing an optional `palette` table.
M.apply = function(scheme)
	if not scheme or not scheme.palette then
		return
	end

	local palette = {}
	for key, value in pairs(scheme.palette) do
		palette[key] = value
	end

	local base_bg = tostring(palette.bg)
	local base_fg = tostring(palette.fg)

	palette.bg = {}
	palette.fg = {}
	for i = 1, 10 do
		palette.bg[i] = M.mix(base_bg, base_fg, 0.05 * (i - 3))
		palette.fg[i] = M.mix(base_fg, base_bg, 0.05 * (i - 3))
	end

	local set_hl = vim.api.nvim_set_hl

	-- Core window and float highlights
	set_hl(0, "StatusLine", { bg = palette.bg[3], fg = palette.fg[10] })
	set_hl(0, "StatusLineNC", { bg = palette.bg[3], fg = palette.bg[10] })
	set_hl(0, "WinSeparator", { bg = palette.bg[3], fg = palette.bg[2] })
	set_hl(0, "EndOfBuffer", { fg = palette.bg[6] })
	set_hl(0, "CursorLine", { bg = palette.bg[5] })
	set_hl(0, "CursorLineNr", { bg = palette.bg[3] })
	set_hl(0, "SignColumn", { bg = palette.bg[3] })
	set_hl(0, "Visual", { bg = palette.bg[5] })
	set_hl(0, "FoldColumn", { bg = palette.bg[3], fg = palette.bg[10] })
	set_hl(0, "Pmenu", { bg = palette.bg[3], fg = palette.fg[3] })
	set_hl(0, "PmenuSel", { bg = palette.blue, fg = palette.bg[5] })
	set_hl(0, "PmenuSbar", { bg = palette.bg[5] })
	set_hl(0, "PmenuThumb", { bg = palette.bg[7] })
	set_hl(0, "FloatBorder", { fg = palette.bg[10] })
	set_hl(0, "NormalFloat", { bg = palette.bg[3], fg = palette.fg[3] })
	set_hl(0, "Search", { bg = palette.bg[6] })

	-- Completion highlights (blink.cmp)
	set_hl(0, "BlinkCmpMenu", { bg = palette.bg[3], fg = palette.fg[3] })
	set_hl(0, "BlinkCmpMenuBorder", { fg = palette.bg[10] })
	set_hl(0, "BlinkCmpMenuSelection", { bg = palette.bg[5] })
	set_hl(0, "BlinkCmpScrollBarGutter", { bg = palette.bg[4] })
	set_hl(0, "BlinkCmpScrollBarThumb", { bg = palette.bg[7] })
	set_hl(0, "BlinkCmpLabel", { fg = palette.fg[3] })
	set_hl(0, "BlinkCmpLabelDeprecated", { fg = palette.fg[10], strikethrough = true })
	set_hl(0, "BlinkCmpLabelMatch", { fg = palette.cyan, bold = true })
	set_hl(0, "BlinkCmpLabelDetail", { fg = palette.bg[8] })
	set_hl(0, "BlinkCmpLabelDescription", { fg = palette.bg[8] })
	set_hl(0, "BlinkCmpSource", { fg = palette.bg[8] })
	set_hl(0, "BlinkCmpGhostText", { fg = palette.bg[8] })
	set_hl(0, "BlinkCmpDoc", { bg = palette.bg[3], fg = palette.fg[3] })
	set_hl(0, "BlinkCmpDocBorder", { fg = palette.bg[10] })
	set_hl(0, "BlinkCmpDocSeparator", { fg = palette.bg[6] })
	set_hl(0, "BlinkCmpSignatureHelp", { bg = palette.bg[3], fg = palette.fg[3] })
	set_hl(0, "BlinkCmpSignatureHelpBorder", { fg = palette.bg[10] })
	set_hl(0, "BlinkCmpSignatureHelpActiveParameter", { fg = palette.cyan, bold = true })

	set_hl(0, "BlinkCmpKind", { fg = palette.magenta })
	for _, kind in ipairs({ "Class", "Enum", "Struct", "Interface", "Constructor" }) do
		set_hl(0, "BlinkCmpKind" .. kind, { fg = palette.green })
	end
	for _, kind in ipairs({ "Method", "Field", "EnumMember", "Property", "Event", "Operator", "Function" }) do
		set_hl(0, "BlinkCmpKind" .. kind, { fg = palette.blue })
	end
	for _, kind in ipairs({ "Module", "Reference", "Keyword", "Text" }) do
		set_hl(0, "BlinkCmpKind" .. kind, { fg = palette.purple })
	end
	for _, kind in ipairs({ "TypeParameter", "Unit", "Value", "Variable", "Constant", "Color" }) do
		set_hl(0, "BlinkCmpKind" .. kind, { fg = palette.cyan })
	end
	for _, kind in ipairs({ "File", "Folder", "Snippet" }) do
		set_hl(0, "BlinkCmpKind" .. kind, { fg = palette.magenta })
	end

	-- Telescope highlights
	set_hl(0, "TelescopeSelection", { bg = palette.bg[5] })
	set_hl(0, "TelescopeSelectionCaret", { bg = palette.bg[5] })
	set_hl(0, "TelescopePreviewNormal", { bg = palette.bg[3] })
	set_hl(0, "TelescopeResultsNormal", { bg = palette.bg[3] })
	set_hl(0, "TelescopePromptNormal", { bg = palette.bg[3] })
	set_hl(0, "TelescopePreviewTitle", { fg = palette.fg[1] })
	set_hl(0, "TelescopeResultsTitle", { fg = palette.fg[1] })
	set_hl(0, "TelescopePromptTitle", { fg = palette.fg[1] })
	set_hl(0, "TelescopePreviewBorder", { fg = palette.bg[10] })
	set_hl(0, "TelescopeResultsBorder", { fg = palette.bg[10] })
	set_hl(0, "TelescopePromptBorder", { fg = palette.bg[10] })
	set_hl(0, "TelescopePromptPrefix", { fg = palette.magenta })
	set_hl(0, "TelescopeMatching", { fg = palette.cyan })

	-- Oil.nvim and Which-Key highlights
	set_hl(0, "OilDir", { fg = palette.blue, bold = true })
	set_hl(0, "OilLink", { fg = palette.cyan })
	set_hl(0, "WhichKeyNormal", { bg = palette.bg[3] })
	set_hl(0, "WhichKeyBorder", { fg = palette.bg[10] })
	set_hl(0, "WhichKeyTitle", { fg = palette.fg[1] })
	set_hl(0, "WhichKeyGroup", { fg = palette.purple })
	set_hl(0, "WhichKeyDesc", { fg = palette.fg[3] })

	-- Indent-blankline highlights
	set_hl(0, "IblIndent", { fg = palette.bg[5] })
	set_hl(0, "IblWhitespace", { fg = palette.bg[5] })
	set_hl(0, "IblScope", { fg = palette.bg[8] })
	set_hl(0, "@ibl.indent.char.1", { fg = palette.bg[5] })
	set_hl(0, "@ibl.whitespace.char.1", { fg = palette.bg[5] })
	set_hl(0, "@ibl.scope.char.1", { fg = palette.bg[8] })

	-- Diagnostics highlights
	set_hl(0, "DiagnosticInfo", { fg = palette.blue })
	set_hl(0, "DiagnosticHint", { fg = palette.green })
	set_hl(0, "DiagnosticWarn", { fg = palette.purple })
	set_hl(0, "DiagnosticError", { fg = palette.red })

	set_hl(0, "DiagnosticSignInfo", { fg = palette.blue })
	set_hl(0, "DiagnosticSignHint", { fg = palette.green })
	set_hl(0, "DiagnosticSignWarn", { fg = palette.purple })
	set_hl(0, "DiagnosticSignError", { fg = palette.red })

	set_hl(0, "DiagnosticFloatingInfo", { fg = palette.blue })
	set_hl(0, "DiagnosticFloatingHint", { fg = palette.green })
	set_hl(0, "DiagnosticFloatingWarn", { fg = palette.purple })
	set_hl(0, "DiagnosticFloatingError", { fg = palette.red })

	set_hl(0, "DiagnosticVirtualTextInfo", { fg = palette.blue })
	set_hl(0, "DiagnosticVirtualTextHint", { fg = palette.green })
	set_hl(0, "DiagnosticVirtualTextWarn", { fg = palette.purple })
	set_hl(0, "DiagnosticVirtualTextError", { fg = palette.red })

	set_hl(0, "DiagnosticUnderlineInfo", { sp = palette.blue, underline = true })
	set_hl(0, "DiagnosticUnderlineHint", { sp = palette.green, underline = true })
	set_hl(0, "DiagnosticUnderlineWarn", { sp = palette.purple, underline = true })
	set_hl(0, "DiagnosticUnderlineError", { sp = palette.red, underline = true })

	-- GitSigns highlights
	local low = 0.1
	local high = 0.4
	local git_colors = {
		Add = palette.green,
		Change = palette.blue,
		Changedelete = palette.blue,
		Delete = palette.red,
		Topdelete = palette.red,
		Untracked = palette.magenta,
	}

	for kind, color in pairs(git_colors) do
		local bg_tint = M.mix(palette.bg[3], color, low)
		local staged_fg = M.mix(palette.bg[3], color, high)

		set_hl(0, "GitSigns" .. kind, { fg = color, bold = true })
		set_hl(0, "GitSigns" .. kind .. "Nr", { fg = color })
		set_hl(0, "GitSigns" .. kind .. "Ln", { bg = bg_tint })
		set_hl(0, "GitSigns" .. kind .. "Preview", { fg = color })
		set_hl(0, "GitSignsStaged" .. kind, { fg = staged_fg, bold = true })
		set_hl(0, "GitSignsStaged" .. kind .. "Nr", { fg = color })
		set_hl(0, "GitSignsStaged" .. kind .. "Ln", { bg = bg_tint })
	end

	-- Incline floating winbar highlights
	set_hl(0, "InclineText", { bg = palette.bg[5], fg = palette.fg[3] })
	set_hl(0, "InclineTextNC", { bg = palette.bg[5], fg = palette.fg[9] })

	-- Code folding (nvim-ufo) and sticky context (nvim-treesitter-context)
	set_hl(0, "UfoFoldedBg", { bg = palette.bg[4] })
	set_hl(0, "UfoFoldedFg", { fg = palette.fg[5] })
	set_hl(0, "UfoFoldedEllipsis", { fg = palette.cyan, bg = palette.bg[4], bold = true })
	set_hl(0, "TreesitterContext", { bg = palette.bg[4] })
	set_hl(0, "TreesitterContextLineNumber", { bg = palette.bg[4], fg = palette.fg[8] })
	set_hl(0, "TreesitterContextBottom", { sp = palette.bg[7], underline = true })

	-- Flash navigation highlights
	set_hl(0, "FlashLabel", { bg = palette.magenta, fg = palette.bg[1], bold = true })
	set_hl(0, "FlashMatch", { bg = palette.bg[6], fg = palette.fg[1] })
	set_hl(0, "FlashCurrent", { bg = palette.blue, fg = palette.bg[1], bold = true })

	-- Trouble, Aerial, and Snacks highlights
	set_hl(0, "TroubleNormal", { bg = palette.bg[3], fg = palette.fg[3] })
	set_hl(0, "TroubleNormalNC", { bg = palette.bg[3], fg = palette.fg[5] })
	set_hl(0, "AerialLine", { bg = palette.bg[5], bold = true })
	set_hl(0, "SnacksNotifierBorderInfo", { fg = palette.blue })
	set_hl(0, "SnacksNotifierBorderWarn", { fg = palette.yellow })
	set_hl(0, "SnacksNotifierBorderError", { fg = palette.red })
	set_hl(0, "SnacksDashboardHeader", { fg = palette.blue })
	set_hl(0, "SnacksDashboardKey", { fg = palette.magenta, bold = true })
	set_hl(0, "SnacksDashboardIcon", { fg = palette.cyan })

	-- File explorer highlights (nvim-tree.lua)
	set_hl(0, "NvimTreeSymlink", { fg = palette.bg[10] })
	set_hl(0, "NvimTreeFolderName", { fg = palette.bg[10] })
	set_hl(0, "NvimTreeFolderIcon", { fg = palette.bg[10] })
	set_hl(0, "NvimTreeFileIcon", { fg = palette.bg[10] })
	set_hl(0, "NvimTreeRootFolder", { fg = palette.bg[10] })
	set_hl(0, "NvimTreeEmptyFolderName", { fg = palette.bg[8] })
	set_hl(0, "NvimTreeOpenedFolderName", { fg = palette.fg[5] })
	set_hl(0, "NvimTreeOpenedFile", { fg = palette.fg[5] })
	set_hl(0, "NvimTreeExecFile", { fg = palette.blue })
	set_hl(0, "NvimTreeSpecialFile", { fg = palette.magenta })
	set_hl(0, "NvimTreeImageFile", { fg = palette.bg[10] })
	set_hl(0, "NvimTreeMarkdownFile", { fg = palette.bg[10] })
	set_hl(0, "NvimTreeIndentMarker", { fg = palette.bg[5] })
	set_hl(0, "NvimTreeNormal", { bg = palette.bg[2], fg = palette.bg[10] })
	set_hl(0, "NvimTreeNormalNC", { bg = palette.bg[2], fg = palette.bg[10] })
	set_hl(0, "NvimTreeSignColumn", { bg = palette.bg[2], fg = palette.bg[10] })
	set_hl(0, "NvimTreeWinSeparator", { bg = palette.bg[3], fg = palette.bg[2] })
	set_hl(0, "NvimTreeEndOfBuffer", { fg = palette.bg[2] })
	set_hl(0, "NvimTreeCursorLine", { bg = palette.bg[3] })
	set_hl(0, "NvimTreeGitDirty", { fg = palette.blue })
	set_hl(0, "NvimTreeGitStaged", { fg = palette.green })
	set_hl(0, "NvimTreeGitMerge", { fg = palette.yellow })
	set_hl(0, "NvimTreeGitRenamed", { fg = palette.magenta })
	set_hl(0, "NvimTreeGitNew", { fg = palette.cyan })
	set_hl(0, "NvimTreeGitDeleted", { fg = palette.red })
	set_hl(0, "NvimTreeGitIgnored", { fg = palette.bg[10] })
	set_hl(0, "NvimTreeFileDirty", { link = "NvimTreeGitDirty" })
	set_hl(0, "NvimTreeFileStaged", { link = "NvimTreeGitStaged" })
	set_hl(0, "NvimTreeFileMerge", { link = "NvimTreeGitMerge" })
	set_hl(0, "NvimTreeFileRenamed", { link = "NvimTreeGitRenamed" })
	set_hl(0, "NvimTreeFileNew", { link = "NvimTreeGitNew" })
	set_hl(0, "NvimTreeFileDeleted", { link = "NvimTreeGitDeleted" })
	set_hl(0, "NvimTreeFileIgnored", { link = "NvimTreeGitIgnored" })
	set_hl(0, "NvimTreeWindowPicker", { bg = palette.bg[5], fg = palette.fg[5] })

	-- DAP debugger signs and stopped execution line
	set_hl(0, "DapBreakpoint", { fg = palette.red, bold = true })
	set_hl(0, "DapBreakpointCondition", { fg = palette.yellow, bold = true })
	set_hl(0, "DapBreakpointRejected", { fg = palette.bg[8] })
	set_hl(0, "DapStopped", { fg = palette.green, bold = true })
	set_hl(0, "DapStoppedLine", { bg = M.mix(palette.bg[3], palette.green, 0.15) })

	-- Inline Git conflict markers (git-conflict.nvim)
	set_hl(0, "DiffText", { bg = M.mix(palette.bg[3], palette.blue, 0.25) })
	set_hl(0, "GitConflictCurrent", { bg = M.mix(palette.bg[3], palette.green, 0.18) })
	set_hl(0, "GitConflictCurrentLabel", { bg = M.mix(palette.bg[3], palette.green, 0.35), bold = true })
	set_hl(0, "GitConflictIncoming", { bg = M.mix(palette.bg[3], palette.blue, 0.18) })
	set_hl(0, "GitConflictIncomingLabel", { bg = M.mix(palette.bg[3], palette.blue, 0.35), bold = true })

	-- Render-Markdown headings
	set_hl(0, "RenderMarkdownH1Bg", { bg = M.mix(palette.bg[3], palette.blue, 0.15), fg = palette.blue, bold = true })
	set_hl(0, "RenderMarkdownH2Bg", { bg = M.mix(palette.bg[3], palette.purple, 0.15), fg = palette.purple, bold = true })
	set_hl(0, "RenderMarkdownH3Bg", { bg = M.mix(palette.bg[3], palette.cyan, 0.15), fg = palette.cyan, bold = true })
	set_hl(0, "RenderMarkdownCode", { bg = palette.bg[4] })
end

return M
