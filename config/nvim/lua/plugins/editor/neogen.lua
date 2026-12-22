--- Tree-sitter powered docstring/annotation generator using native `vim.snippet`.

---@type LazySpec
return {
	"danymat/neogen",
	cmd = "Neogen",
	dependencies = { "nvim-treesitter/nvim-treesitter" },
	keys = {
		{ "<leader>dd", "<cmd>Neogen<cr>", desc = "Generate annotation" },
		{ "<leader>df", "<cmd>Neogen func<cr>", desc = "Generate function annotation" },
		{ "<leader>dc", "<cmd>Neogen class<cr>", desc = "Generate class annotation" },
		{ "<leader>dt", "<cmd>Neogen type<cr>", desc = "Generate type annotation" },
		{ "<leader>da", "<cmd>Neogen file<cr>", desc = "Generate file annotation" },
	},
	opts = {
		snippet_engine = "nvim",
		placeholders_hl = "None",
	},
}
