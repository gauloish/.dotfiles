--- Code outline sidebar and symbol navigator backed by LSP and Tree-sitter.

---@type LazySpec
return {
	"stevearc/aerial.nvim",
	cmd = { "AerialToggle", "AerialOpen", "AerialNavToggle" },
	dependencies = {
		"nvim-treesitter/nvim-treesitter",
		"nvim-tree/nvim-web-devicons",
	},
	keys = {
		{ "<leader>co", "<cmd>AerialToggle!<cr>", desc = "Toggle code outline (Aerial)" },
		{
			"<leader>fa",
			function()
				require("telescope").load_extension("aerial")
				require("telescope").extensions.aerial.aerial()
			end,
			desc = "Find document symbols (Aerial)",
		},
	},
	opts = {
		backends = { "lsp", "treesitter", "markdown", "man" },
		layout = {
			default_direction = "prefer_right",
			min_width = 28,
			max_width = { 40, 0.25 },
		},
		attach_mode = "global",
		filter_kind = false,
		show_guides = true,
	},
}
