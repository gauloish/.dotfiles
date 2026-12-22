--- Sticky scroll context header showing enclosing functions, classes, and blocks.

---@type LazySpec
return {
	"nvim-treesitter/nvim-treesitter-context",
	event = "BufReadPost",
	dependencies = { "nvim-treesitter/nvim-treesitter" },
	keys = {
		{ "<leader>uc", "<cmd>TSContext toggle<cr>", desc = "Toggle sticky code context" },
	},
	opts = {
		enable = true,
		max_lines = 3,
		trim_scope = "outer",
		mode = "cursor",
	},
}
