--- Multi-file repository diff explorer, file history viewer, and 3-way merge tool.

---@type LazySpec
return {
	"sindrets/diffview.nvim",
	cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewToggleFiles", "DiffviewFocusFiles", "DiffviewFileHistory" },
	dependencies = { "nvim-tree/nvim-web-devicons" },
	keys = {
		{
			"<leader>gv",
			function()
				local view = require("diffview.lib").get_current_view()
				if view then
					vim.cmd("DiffviewClose")
				else
					vim.cmd("DiffviewOpen")
				end
			end,
			desc = "Toggle Diffview",
		},
		{ "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "Current file Git history" },
		{ "<leader>gH", "<cmd>DiffviewFileHistory<cr>", desc = "Repository Git history" },
	},
	opts = {
		enhanced_diff_hl = true,
		view = {
			merge_tool = {
				layout = "diff3_mixed",
			},
		},
	},
}
