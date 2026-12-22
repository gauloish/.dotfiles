--- Inline hex/RGB/CSS color previewer via catgoose/nvim-colorizer.lua.

---@type LazySpec
return {
	"catgoose/nvim-colorizer.lua",
	event = "BufReadPre",
	opts = {
		filetypes = { "*", "!lazy", "!mason", "!oil" },
	},
}
