--- Unobtrusive bottom-right LSP progress indicator via fidget.nvim.

---@type LazySpec
return {
	"j-hui/fidget.nvim",
	event = "LspAttach",
	opts = {
		notification = {
			window = {
				winblend = 0,
				border = "rounded",
			},
		},
	},
}
