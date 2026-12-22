--- VS Code-style two-tier side-by-side diff and 3-way merge engine via codediff.nvim.

---@type LazySpec
return {
	"esmuellert/codediff.nvim",
	cmd = "CodeDiff",
	keys = {
		{ "<leader>gV", "<cmd>CodeDiff<cr>", desc = "Open CodeDiff side-by-side diff" },
	},
	opts = {},
}
