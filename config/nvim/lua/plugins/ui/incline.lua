--- Floating per-window filename indicator complementing `laststatus = 3`.

---@type LazySpec
return {
	"b0o/incline.nvim",
	event = "BufReadPost",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	config = function()
		local get_icon = require("nvim-web-devicons").get_icon

		require("incline").setup({
			window = {
				padding = 0,
				margin = { horizontal = 0 },
			},
			ignore = {
				filetypes = { "gitcommit", "gitrebase", "oil", "NvimTree" },
			},
			render = function(props)
				local path = vim.api.nvim_buf_get_name(props.buf)
				local filename = vim.fn.fnamemodify(path, ":t")
				if filename == "" then
					filename = "[empty]"
				end

				local icon = get_icon(filename)
				local prefix = icon and (" " .. icon) or ""
				local group = props.win == vim.api.nvim_get_current_win() and "InclineText" or "InclineTextNC"

				return { prefix, " ", filename, " ", group = group }
			end,
		})
	end,
}
