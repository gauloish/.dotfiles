--- Runtime environment detection helpers used to keep Git editor sessions fast and minimal.

local M = {}

---@type string[]
local GIT_EDITOR_PATTERNS = {
	"COMMIT_EDITMSG$",
	"MERGE_MSG$",
	"SQUASH_MSG$",
	"TAG_EDITMSG$",
	"NOTES_EDITMSG$",
	"git%-rebase%-todo$",
	"addp%-hunk%-edit%.diff$",
}

--- Check whether Neovim was launched as Git's commit/rebase editor.
---@return boolean is_git True when the active filetype or startup arguments target a Git editor buffer.
M.is_git_editor = function()
	local ft = vim.bo.filetype
	if ft == "gitcommit" or ft == "gitrebase" then
		return true
	end

	local argv = vim.fn.argv()
	if type(argv) ~= "table" then
		return false
	end

	for _, arg in ipairs(argv) do
		for _, pattern in ipairs(GIT_EDITOR_PATTERNS) do
			if arg:match(pattern) then
				return true
			end
		end
	end

	return false
end

return M
