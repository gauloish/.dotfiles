--- SQL database explorer and query runner (PostgreSQL, DuckDB, SQLite) with blink.cmp completion.

---@type LazySpec
return {
	"kristijanhusak/vim-dadbod-ui",
	cmd = { "DBUI", "DBUIToggle", "DBUIAddConnection", "DBUIFindBuffer" },
	dependencies = {
		{ "tpope/vim-dadbod", lazy = true },
		{ "kristijanhusak/vim-dadbod-completion", ft = { "sql", "mysql", "plsql" }, lazy = true },
	},
	keys = {
		{ "<leader>Su", "<cmd>DBUIToggle<cr>", desc = "Toggle Database UI (Dadbod)" },
		{ "<leader>Sa", "<cmd>DBUIAddConnection<cr>", desc = "Add database connection" },
		{ "<leader>Sf", "<cmd>DBUIFindBuffer<cr>", desc = "Find database buffer" },
	},
	init = function()
		vim.g.db_ui_use_nerd_fonts = 1
		vim.g.db_ui_show_database_icon = 1
	end,
}
