--- Unified project switcher and automatic per-project session persistence.

---@type LazySpec
return {
	"coffebar/neovim-project",
	cond = function()
		return not require("config.env").is_git_editor()
	end,
	lazy = false,
	priority = 100,
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-telescope/telescope.nvim",
		"Shatur/neovim-session-manager",
	},
	keys = {
		{ "<leader>pp", "<cmd>NeovimProjectDiscover<cr>", desc = "Discover projects" },
		{ "<leader>ph", "<cmd>NeovimProjectHistory<cr>", desc = "Project session history" },
		{ "<leader>pr", "<cmd>NeovimProjectLoadRecent<cr>", desc = "Restore most recent project" },
	},
	opts = {
		projects = {
			"~/dev/*",
			"~/.dotfiles",
			"~/projects/*",
			"~/work/*",
		},
		picker = {
			type = "telescope",
		},
		last_session_on_startup = false,
		dashboard_mode = true,
	},
}
