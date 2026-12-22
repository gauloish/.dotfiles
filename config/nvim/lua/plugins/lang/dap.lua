--- Integrated Debug Adapter Protocol (DAP) suite with dap-view, virtual text, Mason DAP, and Python support.

--- Resolve the Python interpreter hosting `debugpy` (preferring Mason's venv, falling back to system python3).
---@return string python_path Executable path for `nvim-dap-python`.
local function resolve_debugpy_python()
	local mason_python = vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/bin/python"
	if vim.fn.executable(mason_python) == 1 then
		return mason_python
	end
	return "python3"
end

---@type LazySpec
return {
	"mfussenegger/nvim-dap",
	dependencies = {
		{
			"igorlfs/nvim-dap-view",
			opts = {
				auto_toggle = true,
			},
		},
		{
			"theHamsta/nvim-dap-virtual-text",
			opts = {
				commented = true,
			},
		},
		{
			"jay-babu/mason-nvim-dap.nvim",
			dependencies = { "mason-org/mason.nvim" },
			opts = {
				ensure_installed = { "python", "codelldb", "js" },
				automatic_installation = false,
				handlers = {},
			},
		},
		{
			"mfussenegger/nvim-dap-python",
			config = function()
				require("dap-python").setup(resolve_debugpy_python())
			end,
		},
	},
	keys = {
		{ "<F5>", function() require("dap").continue() end, desc = "Debug: Start / Continue" },
		{ "<F9>", function() require("dap").toggle_breakpoint() end, desc = "Debug: Toggle breakpoint" },
		{ "<F10>", function() require("dap").step_over() end, desc = "Debug: Step over" },
		{ "<F11>", function() require("dap").step_into() end, desc = "Debug: Step into" },
		{ "<F12>", function() require("dap").step_out() end, desc = "Debug: Step out" },
		{ "<leader>bc", function() require("dap").continue() end, desc = "Start / Continue debugging" },
		{ "<leader>bb", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
		{
			"<leader>bB",
			function()
				require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: "))
			end,
			desc = "Set conditional breakpoint",
		},
		{ "<leader>bo", function() require("dap").step_over() end, desc = "Step over" },
		{ "<leader>bi", function() require("dap").step_into() end, desc = "Step into" },
		{ "<leader>bO", function() require("dap").step_out() end, desc = "Step out" },
		{ "<leader>br", function() require("dap").repl.toggle() end, desc = "Toggle debug REPL" },
		{ "<leader>bt", function() require("dap").terminate() end, desc = "Terminate debug session" },
		{ "<leader>bu", "<cmd>DapViewToggle<cr>", desc = "Toggle DAP View" },
	},
	config = function()
		vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DapBreakpoint", linehl = "", numhl = "" })
		vim.fn.sign_define(
			"DapBreakpointCondition",
			{ text = "◆", texthl = "DapBreakpointCondition", linehl = "", numhl = "" }
		)
		vim.fn.sign_define("DapBreakpointRejected", { text = "○", texthl = "DapBreakpointRejected", linehl = "", numhl = "" })
		vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DapStopped", linehl = "DapStoppedLine", numhl = "" })
	end,
}
