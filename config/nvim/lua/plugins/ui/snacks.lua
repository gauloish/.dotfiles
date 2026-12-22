--- Modular QoL suite (notifier, input, bigfile, quickfile, dashboard, terminal, words, zen, lazygit).

---@type LazySpec
return {
	"folke/snacks.nvim",
	priority = 900,
	lazy = false,
	---@module 'snacks'
	---@type snacks.Config
	opts = function()
		local is_git = require("config.env").is_git_editor()

		return {
			bigfile = { enabled = true },
			quickfile = { enabled = true },
			explorer = {
				enabled = true,
				replace_netrw = false,
			},
			picker = {
				enabled = true,
				sources = {
					explorer = {
						hidden = true,
						ignored = false,
					},
				},
			},
			notifier = {
				enabled = true,
				timeout = 3000,
			},
			input = { enabled = true },
			words = { enabled = not is_git },
			zen = { enabled = true },
			terminal = {
				enabled = true,
				win = {
					position = "float",
					border = "rounded",
				},
			},
			lazygit = { enabled = true },
			dashboard = {
				enabled = not is_git,
				preset = {
					keys = {
						{ icon = " ", key = "f", desc = "Find File", action = ":Telescope find_files" },
						{ icon = " ", key = "e", desc = "File Explorer", action = ":lua Snacks.explorer()" },
						{ icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
						{ icon = " ", key = "g", desc = "Find Text", action = ":Telescope live_grep" },
						{ icon = " ", key = "p", desc = "Projects", action = ":NeovimProjectDiscover" },
						{ icon = " ", key = "s", desc = "Recent Sessions", action = ":NeovimProjectHistory" },
						{ icon = " ", key = "t", desc = "Colorschemes", action = ":Schemes" },
						{ icon = "󰒲 ", key = "l", desc = "Lazy", action = ":Lazy" },
						{ icon = " ", key = "q", desc = "Quit", action = ":qa" },
					},
				},
			},
		}
	end,
	keys = {
		{
			"<leader>e",
			function()
				Snacks.explorer()
			end,
			desc = "Toggle file explorer (Snacks)",
		},
		{
			"<C-\\>",
			function()
				Snacks.terminal.toggle()
			end,
			mode = { "n", "t" },
			desc = "Toggle floating terminal",
		},
		{
			"<leader>gg",
			function()
				Snacks.lazygit()
			end,
			desc = "Open Lazygit",
		},
		{
			"<leader>uz",
			function()
				Snacks.zen()
			end,
			desc = "Toggle Zen mode",
		},
		{
			"<leader>un",
			function()
				Snacks.notifier.show_history()
			end,
			desc = "Show notification history",
		},
	},
}
