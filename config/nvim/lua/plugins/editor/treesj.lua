--- Structural single-line/multi-line block splitting and joining via Tree-sitter.

---@type LazySpec
return {
	"Wansmer/treesj",
	cmd = { "TSJToggle", "TSJSplit", "TSJJoin" },
	dependencies = { "nvim-treesitter/nvim-treesitter" },
	keys = {
		{ "<leader>cm", "<cmd>TSJToggle<cr>", desc = "Toggle split/join code block" },
	},
	opts = {
		use_default_keymaps = false,
		max_join_length = 120,
	},
}
