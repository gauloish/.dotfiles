--- Guided structural refactorings (extract function, extract variable, inline variable).

---@type LazySpec
return {
	"ThePrimeagen/refactoring.nvim",
	cmd = "Refactor",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-treesitter/nvim-treesitter",
	},
	keys = {
		{
			"<leader>cr",
			function()
				require("refactoring").select_refactor()
			end,
			mode = { "n", "x" },
			desc = "Select refactoring action",
		},
		{
			"<leader>ce",
			function()
				return require("refactoring").refactor("Extract Function")
			end,
			mode = "x",
			expr = true,
			desc = "Extract function",
		},
		{
			"<leader>ci",
			function()
				return require("refactoring").refactor("Inline Variable")
			end,
			mode = { "n", "x" },
			expr = true,
			desc = "Inline variable",
		},
	},
	opts = {},
}
