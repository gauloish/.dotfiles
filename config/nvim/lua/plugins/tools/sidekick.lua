--- Interactive Antigravity CLI (`agy`) side-pane bridge with context piping and safe buffer reload.

---@type LazySpec
return {
	"folke/sidekick.nvim",
	dependencies = { "folke/snacks.nvim" },
	---@module 'sidekick'
	---@type sidekick.Config
	opts = {
		nes = {
			enabled = false,
		},
		copilot = {
			status = {
				enabled = false,
			},
		},
		cli = {
			picker = "telescope",
			win = {
				layout = "right",
				split = {
					width = 80,
				},
			},
			tools = {
				antigravity = {
					cmd = { "agy" },
				},
			},
		},
	},
	keys = {
		{
			"<leader>at",
			function()
				require("sidekick.cli").toggle({ name = "antigravity", focus = true })
			end,
			mode = { "n", "t", "i", "x" },
			desc = "Toggle Antigravity CLI panel (Sidekick)",
		},
		{
			"<leader>as",
			function()
				require("sidekick.cli").send({ name = "antigravity", msg = "{this}" })
			end,
			mode = { "x", "n" },
			desc = "Send selection/context to Antigravity CLI",
		},
		{
			"<leader>af",
			function()
				require("sidekick.cli").send({ name = "antigravity", msg = "{file}" })
			end,
			desc = "Send current file to Antigravity CLI",
		},
		{
			"<leader>ad",
			function()
				require("sidekick.cli").send({ name = "antigravity", msg = "{diagnostics}" })
			end,
			desc = "Send diagnostics to Antigravity CLI",
		},
	},
}
