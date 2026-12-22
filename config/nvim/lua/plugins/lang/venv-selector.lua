--- Interactive Python virtual environment selector syncing basedpyright and nvim-dap-python.

---@type LazySpec
return {
	"linux-cultist/venv-selector.nvim",
	branch = "main",
	ft = "python",
	cmd = { "VenvSelect" },
	dependencies = {
		"neovim/nvim-lspconfig",
		"nvim-telescope/telescope.nvim",
	},
	keys = {
		{ "<leader>cv", "<cmd>VenvSelect<cr>", desc = "Select Python virtual environment" },
	},
	opts = {
		options = {
			notify_user_on_venv_activation = true,
		},
	},
}
