--- Native Lua statusline reproducing the minimal layout formerly built with feline.nvim.

local M = {}

---@type table<string, string>
local MODE_ALIASES = {
	["n"] = "NORMAL",
	["no"] = "OP",
	["nov"] = "OP",
	["noV"] = "OP",
	["no\22"] = "OP",
	["niI"] = "NORMAL",
	["niR"] = "NORMAL",
	["niV"] = "NORMAL",
	["v"] = "VISUAL",
	["vs"] = "VISUAL",
	["V"] = "LINES",
	["Vs"] = "LINES",
	["\22"] = "BLOCK",
	["\22s"] = "BLOCK",
	["s"] = "SELECT",
	["S"] = "SELECT",
	["\19"] = "BLOCK",
	["i"] = "INSERT",
	["ic"] = "INSERT",
	["ix"] = "INSERT",
	["R"] = "REPLACE",
	["Rc"] = "REPLACE",
	["Rv"] = "V-REPLACE",
	["Rx"] = "REPLACE",
	["c"] = "COMMAND",
	["cv"] = "COMMAND",
	["ce"] = "COMMAND",
	["r"] = "ENTER",
	["rm"] = "MORE",
	["r?"] = "CONFIRM",
	["!"] = "SHELL",
	["t"] = "TERM",
	["nt"] = "TERM",
}

---@type table<string, boolean>
local MINIMAL_FILETYPES = {
	TelescopePrompt = true,
	oil = true,
	lazy = true,
	mason = true,
	qf = true,
	help = true,
	checkhealth = true,
}

--- Escape percent signs so filenames or branch names are never evaluated as statusline items.
---@param text string Raw string to escape.
---@return string escaped Statusline-safe string.
local function escape_stl(text)
	return (text:gsub("%%", "%%%%"))
end

--- Render the current Vim mode indicator.
---@return string segment Mode label prefixed with a vertical bar.
local function mode_segment()
	local mode = vim.api.nvim_get_mode().mode
	local label = MODE_ALIASES[mode] or "NONE"
	return ("▊ %s"):format(label)
end

--- Render Git branch and diff counters from gitsigns buffer variables when available.
---@return string segment Git segment or empty string outside Git repositories.
local function git_segment()
	local head = vim.b.gitsigns_head
	if not head or head == "" then
		return ""
	end

	local status = vim.b.gitsigns_status_dict or {}
	local added = status.added or 0
	local deleted = status.removed or 0
	local changed = status.changed or 0

	return ("  %s +%d -%d ~%d "):format(escape_stl(head), added, deleted, changed)
end

--- Render the current buffer path and modified flag.
---@return string segment Centered file path segment.
local function file_segment()
	local is_narrow = vim.fn.winwidth(0) < 100
	local path = vim.fn.expand(is_narrow and "%:~:." or "%:p:~")
	if path == "" then
		path = "[empty]"
	end

	local modified = vim.bo.modified and " [+]" or ""
	return ("%s%s"):format(escape_stl(path), modified)
end

--- Render buffer diagnostic error and warning counts with dynamic severity highlights.
---@return string segment Formatted diagnostic counters with embedded highlight groups.
local function diagnostics_segment()
	local errors = #vim.diagnostic.get(0, { severity = vim.diagnostic.severity.ERROR })
	local warnings = #vim.diagnostic.get(0, { severity = vim.diagnostic.severity.WARN })

	local err_hl = errors > 0 and "%#DiagnosticError#" or "%#StatusLine#"
	local warn_hl = warnings > 0 and "%#DiagnosticWarn#" or "%#StatusLine#"

	return ("%s %d %s %d%%#StatusLine#"):format(err_hl, errors, warn_hl, warnings)
end

--- Render the buffer filetype prefixed with its devicon when available.
---@return string segment Filetype label or empty string for buffers without a filetype.
local function filetype_segment()
	local ft = vim.bo.filetype
	if ft == "" then
		return ""
	end

	local icon = ""
	local ok, devicons = pcall(require, "nvim-web-devicons")
	if ok then
		icon = devicons.get_icon_by_filetype(ft) or ""
	end

	if icon ~= "" then
		return (" %s %s "):format(icon, escape_stl(ft))
	end
	return (" %s "):format(escape_stl(ft))
end

--- Render the 1-based cursor line and column position.
---@return string segment Formatted cursor position.
local function cursor_segment()
	local line, col = unpack(vim.api.nvim_win_get_cursor(0))
	return ("≡ Ln %d, Col %d "):format(line, col + 1)
end

--- Evaluate and return the complete statusline expression for the current window.
---@return string statusline Rendered Neovim statusline string.
M.render = function()
	local ft = vim.bo.filetype
	local bt = vim.bo.buftype

	if MINIMAL_FILETYPES[ft] or bt == "terminal" then
		return table.concat({
			"%#StatusLine#",
			mode_segment(),
			" %=%#StatusLineNC#",
			file_segment(),
			"%#StatusLine#%= ",
			filetype_segment(),
			cursor_segment(),
		})
	end

	local parts = {
		"%#StatusLine#",
		mode_segment(),
		" ",
		git_segment(),
		"%=",
		"%#StatusLineNC#",
		file_segment(),
		"%#StatusLine#",
		"%=",
	}

	if vim.fn.winwidth(0) >= 80 then
		table.insert(parts, diagnostics_segment())
		table.insert(parts, " ")
		table.insert(parts, filetype_segment())
	end

	table.insert(parts, cursor_segment())
	return table.concat(parts)
end

--- Activate the native Lua statusline globally.
M.setup = function()
	vim.opt.statusline = "%!v:lua.require('config.statusline').render()"
end

return M
