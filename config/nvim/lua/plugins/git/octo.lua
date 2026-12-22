--- GitHub Pull Requests, reviews, and Issues client powered by the installed `gh` CLI.

---@type LazySpec
return {
	"pwntester/octo.nvim",
	cmd = "Octo",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-telescope/telescope.nvim",
		"nvim-tree/nvim-web-devicons",
	},
	keys = {
		{ "<leader>go", "<cmd>Octo pr list<cr>", desc = "List GitHub pull requests (Octo)" },
		{ "<leader>gi", "<cmd>Octo issue list<cr>", desc = "List GitHub issues (Octo)" },
	},
	opts = {
		picker = "telescope",
		enable_builtin = true,
	},
}
