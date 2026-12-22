--- Indentation and active scope guides via indent-blankline v3.

---@type LazySpec
return {
	"lukas-reineke/indent-blankline.nvim",
	main = "ibl",
	event = "BufReadPost",
	opts = {
		indent = {
			highlight = "IblIndent",
			char = "▏",
		},
		whitespace = {
			highlight = "IblWhitespace",
		},
		scope = {
			highlight = "IblScope",
			show_start = false,
			show_end = false,
		},
		exclude = {
			filetypes = {
				"help",
				"lazy",
				"mason",
				"oil",
				"gitcommit",
				"gitrebase",
				"checkhealth",
			},
		},
	},
}
