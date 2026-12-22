--- Interactive keymap discovery popup configured with named groups.

---@type LazySpec
return {
	"folke/which-key.nvim",
	event = "VeryLazy",
	---@module 'which-key'
	---@type wk.Opts
	opts = {
		preset = "modern",
		delay = 250,
		win = {
			border = "rounded",
		},
		spec = {
			{ "<leader>f", group = "find" },
			{ "<leader>g", group = "git / format" },
			{ "<leader>d", group = "docs" },
			{ "<leader>x", group = "diagnostics" },
			{ "gr", group = "lsp" },
		},
	},
	keys = {
		{
			"<leader>?",
			function()
				require("which-key").show({ global = false })
			end,
			desc = "Show buffer local keymaps",
		},
	},
}
