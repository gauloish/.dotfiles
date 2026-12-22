--- In-editor HTTP, GraphQL, gRPC, and WebSocket client for `.http` and `.rest` files.

---@type LazySpec
return {
	"mistweaverco/kulala.nvim",
	ft = { "http", "rest" },
	keys = {
		{ "<leader>Rs", function() require("kulala").run() end, ft = { "http", "rest" }, desc = "Send HTTP request" },
		{ "<leader>Ra", function() require("kulala").run_all() end, ft = { "http", "rest" }, desc = "Send all HTTP requests" },
		{ "<leader>Rr", function() require("kulala").replay() end, ft = { "http", "rest" }, desc = "Replay last HTTP request" },
		{ "<leader>Rt", function() require("kulala").toggle_view() end, ft = { "http", "rest" }, desc = "Toggle body/headers view" },
	},
	opts = {
		global_keymaps = false,
	},
}
