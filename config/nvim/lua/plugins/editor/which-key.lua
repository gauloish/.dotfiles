--- Interactive keymap discovery popup configured with unified IDE namespace groups.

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
			{ "<leader>a", group = "ai (antigravity)" },
			{ "<leader>b", group = "debug (dap)" },
			{ "<leader>c", group = "code / format / refactor" },
			{ "<leader>d", group = "docs (neogen)" },
			{ "<leader>f", group = "find" },
			{ "<leader>g", group = "git" },
			{ "<leader>h", group = "grapple (pinned files)" },
			{ "<leader>o", group = "overseer (tasks)" },
			{ "<leader>p", group = "projects" },
			{ "<leader>R", group = "rest (kulala)" },
			{ "<leader>S", group = "sql (dadbod)" },
			{ "<leader>t", group = "tests (neotest)" },
			{ "<leader>u", group = "ui / toggles / undo" },
			{ "<leader>x", group = "diagnostics / trouble" },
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
