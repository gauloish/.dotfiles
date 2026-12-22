--- Tree-sitter parser management and native highlighting for nvim-treesitter (`main` branch).

---@type string[]
local ENSURE_PARSERS = {
	"python",
	"lua",
	"luadoc",
	"vim",
	"vimdoc",
	"query",
	"c",
	"cpp",
	"cmake",
	"make",
	"bash",
	"fish",
	"json",
	"yaml",
	"toml",
	"markdown",
	"markdown_inline",
	"sql",
	"dockerfile",
	"gitcommit",
	"git_rebase",
	"diff",
	"regex",
	"typescript",
	"tsx",
	"javascript",
	"html",
	"css",
	"jsdoc",
}

---@type LazySpec
return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",
	config = function()
		local ts = require("nvim-treesitter")
		ts.setup()

		-- Install only missing parsers asynchronously, skipping quick Git commit sessions.
		vim.api.nvim_create_autocmd("VimEnter", {
			group = vim.api.nvim_create_augroup("DotfilesTreesitterInstall", { clear = true }),
			once = true,
			callback = function()
				local ft = vim.bo.filetype
				if ft == "gitcommit" or ft == "gitrebase" then
					return
				end

				local installed = {}
				for _, lang in ipairs(ts.get_installed()) do
					installed[lang] = true
				end

				local missing = vim.tbl_filter(function(lang)
					return not installed[lang]
				end, ENSURE_PARSERS)

				if #missing > 0 then
					pcall(ts.install, missing)
				end
			end,
		})

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("DotfilesTreesitterHighlight", { clear = true }),
			desc = "Enable native Neovim Tree-sitter highlighting when a parser is available",
			callback = function(ev)
				pcall(vim.treesitter.start, ev.buf)
			end,
		})
	end,
}
