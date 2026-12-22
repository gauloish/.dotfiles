--- Project- and Git-branch-scoped file pinning (working set) via grapple.nvim.

---@type LazySpec
return {
	"cbochs/grapple.nvim",
	cmd = "Grapple",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	opts = {
		scope = "git_branch",
		icons = true,
		win_opts = {
			border = "rounded",
		},
	},
	keys = {
		{ "<leader>ha", "<cmd>Grapple toggle<cr>", desc = "Pin/unpin current file" },
		{ "<leader>hh", "<cmd>Grapple toggle_tags<cr>", desc = "Open pinned files menu" },
		{ "<leader>1", "<cmd>Grapple select index=1<cr>", desc = "Jump to pinned file 1" },
		{ "<leader>2", "<cmd>Grapple select index=2<cr>", desc = "Jump to pinned file 2" },
		{ "<leader>3", "<cmd>Grapple select index=3<cr>", desc = "Jump to pinned file 3" },
		{ "<leader>4", "<cmd>Grapple select index=4<cr>", desc = "Jump to pinned file 4" },
		{ "<leader>5", "<cmd>Grapple select index=5<cr>", desc = "Jump to pinned file 5" },
	},
}
