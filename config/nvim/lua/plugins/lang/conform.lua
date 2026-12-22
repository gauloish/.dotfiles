--- Code formatting with conform.nvim, auto-format on save, and manual `<leader>cf`.

---@type LazySpec
return {
	"stevearc/conform.nvim",
	event = "BufWritePre",
	cmd = { "ConformInfo" },
	keys = {
		{
			"<leader>cf",
			function()
				require("conform").format({ async = true, lsp_format = "fallback" })
			end,
			mode = { "n", "v" },
			desc = "Format buffer or selection",
		},
	},
	---@module 'conform'
	---@type conform.setupOpts
	opts = {
		formatters_by_ft = {
			python = { "ruff_organize_imports", "ruff_format" },
			lua = { "stylua" },
			c = { "clang-format" },
			cpp = { "clang-format" },
			sh = { "shfmt" },
			bash = { "shfmt" },
			json = { "prettierd", "prettier", stop_after_first = true },
			jsonc = { "prettierd", "prettier", stop_after_first = true },
			yaml = { "prettierd", "prettier", stop_after_first = true },
			markdown = { "prettierd", "prettier", stop_after_first = true },
			sql = { "sql_formatter" },
			javascript = { "prettierd", "prettier", stop_after_first = true },
			javascriptreact = { "prettierd", "prettier", stop_after_first = true },
			typescript = { "prettierd", "prettier", stop_after_first = true },
			typescriptreact = { "prettierd", "prettier", stop_after_first = true },
			html = { "prettierd", "prettier", stop_after_first = true },
			css = { "prettierd", "prettier", stop_after_first = true },
		},
		--- Determine whether automatic formatting on save should run for a buffer.
		---@param bufnr integer Buffer handle being written.
		---@return table? format_opts Conform options table, or `nil` to skip auto-formatting.
		format_on_save = function(bufnr)
			local ft = vim.bo[bufnr].filetype
			if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
				return nil
			end
			if ft == "gitcommit" or ft == "gitrebase" then
				return nil
			end

			return {
				timeout_ms = 2000,
				lsp_format = "fallback",
			}
		end,
	},
}
