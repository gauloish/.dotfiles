--- Magit-inspired full Git client inside native Neovim buffers.

---@type LazySpec
return {
	"NeogitOrg/neogit",
	cmd = "Neogit",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"sindrets/diffview.nvim",
		"nvim-telescope/telescope.nvim",
	},
	keys = {
		{ "<leader>gn", "<cmd>Neogit<cr>", desc = "Open Neogit status" },
	},
	opts = {
		graph_style = "unicode",
		integrations = {
			telescope = true,
			diffview = true,
		},
	},
}
