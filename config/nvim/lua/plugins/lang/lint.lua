--- Asynchronous external linting via nvim-lint for linters not covered by LSP servers.

---@type string[]
local ESLINT_CONFIG_MARKERS = {
	"eslint.config.js",
	"eslint.config.mjs",
	"eslint.config.cjs",
	"eslint.config.ts",
	".eslintrc",
	".eslintrc.js",
	".eslintrc.cjs",
	".eslintrc.json",
	".eslintrc.yml",
	".eslintrc.yaml",
}

--- Check whether the project containing `bufnr` defines an ESLint configuration file.
---@param bufnr integer Buffer handle to inspect.
---@return boolean found True if an ESLint config file exists in or above the buffer's directory.
local function has_eslint_config(bufnr)
	local filepath = vim.api.nvim_buf_get_name(bufnr)
	if filepath == "" then
		return false
	end
	return vim.fs.root(filepath, ESLINT_CONFIG_MARKERS) ~= nil
end

---@type LazySpec
return {
	"mfussenegger/nvim-lint",
	ft = { "sh", "bash", "dockerfile", "javascript", "javascriptreact", "typescript", "typescriptreact" },
	config = function()
		local lint = require("lint")

		lint.linters_by_ft = {
			sh = { "shellcheck" },
			bash = { "shellcheck" },
			dockerfile = { "hadolint" },
			javascript = { "eslint_d" },
			javascriptreact = { "eslint_d" },
			typescript = { "eslint_d" },
			typescriptreact = { "eslint_d" },
		}

		vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
			group = vim.api.nvim_create_augroup("DotfilesNvimLint", { clear = true }),
			desc = "Run available nvim-lint linters for the current buffer",
			callback = function(ev)
				local ft = vim.bo[ev.buf].filetype
				local configured = lint.linters_by_ft[ft]
				if not configured or #configured == 0 then
					return
				end

				local runnable = {}
				for _, name in ipairs(configured) do
					local linter = lint.linters[name]
					local cmd = type(linter) == "table" and linter.cmd or name
					local cmd_name = type(cmd) == "function" and cmd() or cmd

					local allow = type(cmd_name) == "string" and vim.fn.executable(cmd_name) == 1
					if allow and name == "eslint_d" then
						allow = has_eslint_config(ev.buf)
					end

					if allow then
						table.insert(runnable, name)
					end
				end

				if #runnable > 0 then
					lint.try_lint(runnable)
				end
			end,
		})
	end,
}
