--- Native Neovim AI chat and inline editing backed by Google Antigravity CLI over ACP (`agy acp`).

---@type LazySpec
return {
	"olimorris/codecompanion.nvim",
	cmd = { "CodeCompanion", "CodeCompanionChat", "CodeCompanionActions", "CodeCompanionCmd" },
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-treesitter/nvim-treesitter",
	},
	keys = {
		{ "<leader>aa", "<cmd>CodeCompanionChat Toggle<cr>", mode = { "n", "v" }, desc = "Toggle Antigravity chat" },
		{ "<leader>ac", "<cmd>CodeCompanionActions<cr>", mode = { "n", "v" }, desc = "Antigravity actions palette" },
		{ "<leader>ai", ":CodeCompanion ", mode = { "n", "v" }, desc = "Antigravity inline prompt" },
		{ "<leader>av", "<cmd>CodeCompanionChat Add<cr>", mode = "v", desc = "Add selection to Antigravity chat" },
	},
	config = function()
		require("codecompanion").setup({
			adapters = {
				acp = {
					antigravity = function()
						local helpers = require("codecompanion.adapters.acp.helpers")
						return {
							name = "antigravity",
							formatted_name = "Antigravity",
							type = "acp",
							roles = {
								llm = "assistant",
								user = "user",
							},
							opts = {
								vision = true,
							},
							commands = {
								default = { "agy", "acp" },
							},
							defaults = {
								mcpServers = {},
								timeout = 20000,
							},
							parameters = {
								protocolVersion = 1,
								clientCapabilities = {
									fs = { readTextFile = true, writeTextFile = true },
								},
								clientInfo = {
									name = "CodeCompanion.nvim",
									version = "1.0.0",
								},
							},
							handlers = {
								lifecycle = {
									setup = function()
										return true
									end,
									auth = function()
										-- Antigravity CLI reuses the active Google sign-in stored by `agy`.
										return true
									end,
								},
								request = {
									build_messages = helpers.build_messages,
								},
							},
						}
					end,
				},
			},
			interactions = {
				chat = {
					adapter = "antigravity",
				},
				inline = {
					adapter = "antigravity",
				},
				cmd = {
					adapter = "antigravity",
				},
			},
			display = {
				chat = {
					window = {
						border = "rounded",
					},
				},
			},
		})
	end,
}
