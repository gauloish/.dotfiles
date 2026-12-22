--- Buffer-based filesystem explorer replacing netrw and telescope-file-browser.

---@type LazySpec
return {
	"stevearc/oil.nvim",
	-- Loaded eagerly so opening directories directly (e.g. `nvim .`) uses Oil instead of netrw.
	lazy = false,
	dependencies = { "nvim-tree/nvim-web-devicons" },
	keys = {
		{ "-", "<cmd>Oil<cr>", desc = "Open parent directory (Oil)" },
		{ "<leader>E", "<cmd>Oil --float<cr>", desc = "Open directory buffer (Oil float)" },
	},
	---@module 'oil'
	---@type oil.SetupOpts
	opts = {
		default_file_explorer = true,
		columns = { "icon" },
		view_options = {
			show_hidden = true,
		},
		float = {
			padding = 2,
			max_width = 0.8,
			max_height = 0.7,
			border = "rounded",
		},
	},
}
