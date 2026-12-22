--- Fuzzy finder for files, live grep, buffers, help tags, and `:Schemes`.

---@type LazySpec
return {
	"nvim-telescope/telescope.nvim",
	cmd = "Telescope",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-tree/nvim-web-devicons",
		{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
	},
	keys = {
		{ "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find files" },
		{ "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Live grep" },
		{ "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "List buffers" },
		{ "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Search help tags" },
		{ "<leader>fc", "<cmd>Telescope current_buffer_fuzzy_find<cr>", desc = "Search current buffer" },
	},
	config = function()
		local telescope = require("telescope")
		local actions = require("telescope.actions")

		telescope.setup({
			defaults = {
				layout_strategy = "horizontal",
				sorting_strategy = "ascending",
				layout_config = {
					horizontal = {
						prompt_position = "top",
					},
				},
				file_ignore_patterns = { "^%.git/" },
				preview = {
					treesitter = true,
				},
				prompt_prefix = " >> ",
				selection_caret = " ",
			},
			pickers = {
				find_files = {
					hidden = true,
				},
				live_grep = {
					additional_args = function()
						return { "--hidden", "--glob", "!.git/" }
					end,
					mappings = {
						i = {
							["<C-f>"] = actions.to_fuzzy_refine,
						},
					},
				},
			},
			extensions = {
				fzf = {
					fuzzy = true,
					override_generic_sorter = true,
					override_file_sorter = true,
					case_mode = "smart_case",
				},
			},
		})

		pcall(telescope.load_extension, "fzf")
	end,
}
