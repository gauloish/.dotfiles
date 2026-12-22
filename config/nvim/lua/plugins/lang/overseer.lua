--- Asynchronous task runner supporting Taskfile, Justfile, Makefile, npm scripts, and VS Code tasks.json.

---@type LazySpec
return {
	"stevearc/overseer.nvim",
	cmd = { "OverseerRun", "OverseerToggle", "OverseerTaskAction", "OverseerInfo", "OverseerBuild" },
	keys = {
		{ "<leader>or", "<cmd>OverseerRun<cr>", desc = "Run project task" },
		{ "<leader>ot", "<cmd>OverseerToggle<cr>", desc = "Toggle task list" },
		{ "<leader>oa", "<cmd>OverseerTaskAction<cr>", desc = "Run action on task" },
		{
			"<leader>ol",
			function()
				local overseer = require("overseer")
				local tasks = overseer.list_tasks({ recent_first = true })
				if vim.tbl_isempty(tasks) then
					vim.notify("No previous Overseer tasks found", vim.log.levels.WARN)
				else
					overseer.run_action(tasks[1], "restart")
				end
			end,
			desc = "Restart most recent task",
		},
	},
	opts = {
		task_list = {
			direction = "bottom",
			min_height = 12,
			max_height = 20,
		},
		form = {
			border = "rounded",
		},
		confirm = {
			border = "rounded",
		},
		task_win = {
			border = "rounded",
		},
	},
}
