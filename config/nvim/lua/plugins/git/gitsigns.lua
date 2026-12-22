--- Git gutter signs, inline blame, and buffer-local hunk navigation/actions.

---@type LazySpec
return {
	"lewis6991/gitsigns.nvim",
	event = { "BufReadPre", "BufNewFile" },
	opts = {
		signs = {
			add = { text = "│" },
			change = { text = "│" },
			delete = { text = "_" },
			topdelete = { text = "‾" },
			changedelete = { text = "~" },
			untracked = { text = "┆" },
		},
		signs_staged = {
			add = { text = "│" },
			change = { text = "│" },
			delete = { text = "_" },
			topdelete = { text = "‾" },
			changedelete = { text = "~" },
			untracked = { text = "┆" },
		},
		sign_priority = 0,
		current_line_blame = true,
		current_line_blame_formatter = "<author>, <author_time:%d/%m/%Y>: <summary>",
		update_debounce = 200,
		max_file_length = 50000,
		preview_config = {
			border = "rounded",
			style = "minimal",
			relative = "cursor",
			row = 0,
			col = 1,
		},
		--- Register buffer-local Git hunk keymaps when gitsigns attaches to a tracked buffer.
		---@param bufnr integer Buffer handle attached by gitsigns.
		on_attach = function(bufnr)
			local gs = require("gitsigns")

			--- Bind a buffer-local keymap with consistent description and silent flags.
			---@param mode string|string[] Vim mode(s) for the mapping.
			---@param lhs string Key sequence.
			---@param rhs string|fun() Target command or callback.
			---@param desc string Description shown in which-key.
			local function map(mode, lhs, rhs, desc)
				vim.keymap.set(mode, lhs, rhs, { buf = bufnr, silent = true, desc = desc })
			end

			map("n", "]h", function()
				if vim.wo.diff then
					vim.cmd.normal({ "]c", bang = true })
				else
					gs.nav_hunk("next")
				end
			end, "Next Git hunk")

			map("n", "[h", function()
				if vim.wo.diff then
					vim.cmd.normal({ "[c", bang = true })
				else
					gs.nav_hunk("prev")
				end
			end, "Previous Git hunk")

			map("n", "<leader>gp", gs.preview_hunk, "Preview Git hunk")
			map("n", "<leader>gs", gs.stage_hunk, "Stage Git hunk")
			map("v", "<leader>gs", function()
				gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
			end, "Stage selected Git hunk")
			map("n", "<leader>gr", gs.reset_hunk, "Reset Git hunk")
			map("v", "<leader>gr", function()
				gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
			end, "Reset selected Git hunk")
			map("n", "<leader>gb", function()
				gs.blame_line({ full = true })
			end, "Show full Git blame")
			map("n", "<leader>gd", gs.diffthis, "Diff buffer against index")
		end,
	},
}
