--- Integrated multi-language test runner (Python/pytest, Vitest, Jest, C++ GTest) with DAP and Trouble hooks.

---@type LazySpec
return {
	"nvim-neotest/neotest",
	dependencies = {
		"nvim-neotest/nvim-nio",
		"nvim-lua/plenary.nvim",
		"antoinemadec/FixCursorHold.nvim",
		"nvim-treesitter/nvim-treesitter",
		"nvim-neotest/neotest-python",
		"marilari88/neotest-vitest",
		"nvim-neotest/neotest-jest",
		"alfaix/neotest-gtest",
	},
	keys = {
		{ "<leader>tr", function() require("neotest").run.run() end, desc = "Run nearest test" },
		{ "<leader>tt", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Run current test file" },
		{ "<leader>tT", function() require("neotest").run.run(vim.uv.cwd()) end, desc = "Run entire test suite" },
		{ "<leader>td", function() require("neotest").run.run({ strategy = "dap" }) end, desc = "Debug nearest test" },
		{ "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Toggle test summary" },
		{
			"<leader>to",
			function()
				require("neotest").output.open({ enter = true, auto_close = true })
			end,
			desc = "Open test output",
		},
		{ "<leader>tO", function() require("neotest").output_panel.toggle() end, desc = "Toggle test output panel" },
		{ "<leader>tS", function() require("neotest").run.stop() end, desc = "Stop running tests" },
	},
	config = function()
		require("neotest").setup({
			adapters = {
				require("neotest-python")({
					dap = { justMyCode = false },
					runner = "pytest",
				}),
				require("neotest-vitest"),
				require("neotest-jest")({
					jestCommand = "npm test --",
					env = { CI = true },
					cwd = function()
						return vim.uv.cwd()
					end,
				}),
				require("neotest-gtest").setup({}),
			},
			status = { virtual_text = true },
			output = { open_on_run = false },
			quickfix = {
				open = function()
					local ok, trouble = pcall(require, "trouble")
					if ok then
						trouble.open({ mode = "quickfix", focus = false })
					else
						vim.cmd("copen")
					end
				end,
			},
		})
	end,
}
