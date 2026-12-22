--- External LSP, formatter, and linter management via Mason v2 and mason-tool-installer.

---@type string[]
local ENSURE_TOOLS = {
	-- LSP servers (mapped via mason-lspconfig integration)
	"basedpyright",
	"ruff",
	"lua_ls",
	"clangd",
	"bashls",
	"jsonls",
	"yamlls",
	"taplo",
	"marksman",
	"vtsls",
	"html",
	"cssls",
	-- Formatters and linters
	"stylua",
	"clang-format",
	"shfmt",
	"shellcheck",
	"hadolint",
	"prettierd",
	"eslint_d",
	"sql-formatter",
}

---@type LazySpec[]
return {
	{
		"mason-org/mason.nvim",
		cmd = { "Mason", "MasonInstall", "MasonUpdate", "MasonUninstall", "MasonLog" },
		build = ":MasonUpdate",
		opts = {
			ui = {
				border = "rounded",
				width = 0.8,
				height = 0.7,
				icons = {
					package_installed = "●",
					package_pending = "◎",
					package_uninstalled = "○",
				},
				keymaps = {
					check_package_version = "v",
					check_outdated_packages = "o",
					uninstall_package = "d",
					cancel_installation = "c",
					apply_language_filter = "f",
				},
			},
		},
	},
	{
		"mason-org/mason-lspconfig.nvim",
		lazy = true,
		dependencies = {
			"mason-org/mason.nvim",
		},
	},
	{
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		event = "VeryLazy",
		cmd = { "MasonToolsInstall", "MasonToolsUpdate", "MasonToolsClean" },
		dependencies = {
			"mason-org/mason.nvim",
			"mason-org/mason-lspconfig.nvim",
		},
		config = function()
			local ft = vim.bo.filetype
			local is_git_session = ft == "gitcommit" or ft == "gitrebase"

			require("mason-tool-installer").setup({
				ensure_installed = ENSURE_TOOLS,
				auto_update = false,
				run_on_start = not is_git_session,
				start_delay = 2000,
				debounce_hours = 24,
				integrations = {
					["mason-lspconfig"] = true,
				},
			})
		end,
	},
}
