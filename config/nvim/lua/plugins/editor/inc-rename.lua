--- Live incremental buffer preview for LSP symbol renaming.

---@type LazySpec
return {
	"smjonas/inc-rename.nvim",
	cmd = "IncRename",
	keys = {
		{
			"grn",
			function()
				return ":IncRename " .. vim.fn.expand("<cword>")
			end,
			expr = true,
			desc = "Incremental LSP rename",
		},
	},
	opts = {},
}
