--- AST-aware textobjects, navigation motions, and parameter swapping (`main` branch API).

---@type LazySpec
return {
	"nvim-treesitter/nvim-treesitter-textobjects",
	branch = "main",
	event = "BufReadPost",
	dependencies = {
		{ "nvim-treesitter/nvim-treesitter", branch = "main" },
	},
	init = function()
		-- Prevent built-in ftplugin mappings from colliding with Treesitter textobject motions.
		vim.g.no_plugin_maps = true
	end,
	config = function()
		require("nvim-treesitter-textobjects").setup({
			select = {
				lookahead = true,
				selection_modes = {
					["@parameter.outer"] = "v",
					["@function.outer"] = "V",
					["@class.outer"] = "V",
				},
				include_surrounding_whitespace = false,
			},
			move = {
				set_jumps = true,
			},
		})

		local select = require("nvim-treesitter-textobjects.select")
		local move = require("nvim-treesitter-textobjects.move")
		local swap = require("nvim-treesitter-textobjects.swap")

		-- Structural textobject selections
		local select_maps = {
			["af"] = { "@function.outer", "Select outer function" },
			["if"] = { "@function.inner", "Select inner function" },
			["ac"] = { "@class.outer", "Select outer class" },
			["ic"] = { "@class.inner", "Select inner class" },
			["aa"] = { "@parameter.outer", "Select outer parameter" },
			["ia"] = { "@parameter.inner", "Select inner parameter" },
		}
		for lhs, spec in pairs(select_maps) do
			vim.keymap.set({ "x", "o" }, lhs, function()
				select.select_textobject(spec[1], "textobjects")
			end, { desc = spec[2] })
		end

		-- Structural jumps across functions and classes
		vim.keymap.set({ "n", "x", "o" }, "]f", function()
			move.goto_next_start("@function.outer", "textobjects")
		end, { desc = "Next function start" })
		vim.keymap.set({ "n", "x", "o" }, "]F", function()
			move.goto_next_end("@function.outer", "textobjects")
		end, { desc = "Next function end" })
		vim.keymap.set({ "n", "x", "o" }, "[f", function()
			move.goto_previous_start("@function.outer", "textobjects")
		end, { desc = "Previous function start" })
		vim.keymap.set({ "n", "x", "o" }, "[F", function()
			move.goto_previous_end("@function.outer", "textobjects")
		end, { desc = "Previous function end" })

		vim.keymap.set({ "n", "x", "o" }, "]c", function()
			move.goto_next_start("@class.outer", "textobjects")
		end, { desc = "Next class start" })
		vim.keymap.set({ "n", "x", "o" }, "[c", function()
			move.goto_previous_start("@class.outer", "textobjects")
		end, { desc = "Previous class start" })

		-- Parameter swapping
		vim.keymap.set("n", "<leader>cs", function()
			swap.swap_next("@parameter.inner")
		end, { desc = "Swap with next parameter" })
		vim.keymap.set("n", "<leader>cS", function()
			swap.swap_previous("@parameter.inner")
		end, { desc = "Swap with previous parameter" })
	end,
}
