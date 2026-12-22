--- Colorscheme manager and persistence powered by `gauloish/schemes.nvim`.

---@type LazySpec
return {
	"gauloish/schemes.nvim",
	lazy = false,
	priority = 1000,
	keys = {
		{ "<leader>ft", "<cmd>Schemes<cr>", desc = "Select colorscheme" },
	},
	config = function()
		require("schemes").setup({
			after = function(scheme)
				require("theme.highlights").apply(scheme)
			end,
			default = {
				name = "Default",
				background = "dark",
				palette = {
					bg = "#16161b",
					md = "#2c2e33",
					fg = "#cfcfcf",
					red = "#5e0009",
					orange = "#6e5600",
					yellow = "#6e5600",
					green = "#015825",
					cyan = "#007676",
					blue = "#005078",
					purple = "#4c0049",
					magenta = "#4c0049",
				},
				command = function()
					vim.cmd.colorscheme("default")
				end,
			},
			schemes = require("theme.schemes"),
		})
	end,
}
