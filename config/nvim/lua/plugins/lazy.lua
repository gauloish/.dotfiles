--- Bootstrap and configure lazy.nvim with modular auto-imported plugin specs.

local M = {}

--- Ensure lazy.nvim is installed on disk and prepend it to runtimepath.
local function bootstrap_lazy()
	local lazy_path = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

	if not vim.uv.fs_stat(lazy_path) then
		local output = vim.fn.system({
			"git",
			"clone",
			"--filter=blob:none",
			"--branch=stable",
			"https://github.com/folke/lazy.nvim.git",
			lazy_path,
		})

		if vim.v.shell_error ~= 0 then
			vim.api.nvim_echo({
				{ "Failed to clone lazy.nvim:\n", "ErrorMsg" },
				{ output, "WarningMsg" },
				{ "\nPress any key to exit..." },
			}, true, {})
			vim.fn.getchar()
			os.exit(1)
		end
	end

	vim.opt.rtp:prepend(lazy_path)
end

--- Initialize lazy.nvim and auto-import plugin specifications from `plugins/{ui,editor,lang}`.
M.setup = function()
	bootstrap_lazy()

	local augroup = vim.api.nvim_create_augroup("LazyUserGroup", { clear = true })
	vim.api.nvim_create_autocmd("FileType", {
		group = augroup,
		pattern = "lazy",
		desc = "Close lazy.nvim UI with <Esc>",
		callback = function(ev)
			vim.keymap.set("n", "<Esc>", function()
				vim.api.nvim_win_close(0, false)
			end, { buf = ev.buf, nowait = true, desc = "Close lazy.nvim window" })
		end,
	})

	require("lazy").setup({
		spec = {
			{ import = "plugins.ui" },
			{ import = "plugins.editor" },
			{ import = "plugins.git" },
			{ import = "plugins.lang" },
			{ import = "plugins.tools" },
		},
		dev = {
			path = "~/dev",
			patterns = { "gauloish" },
			fallback = true,
		},
		rocks = {
			enabled = false,
		},
		checker = {
			enabled = false,
		},
		change_detection = {
			notify = false,
		},
		performance = {
			rtp = {
				disabled_plugins = {
					"gzip",
					"netrwPlugin",
					"tarPlugin",
					"tohtml",
					"tutor",
					"zipPlugin",
				},
			},
		},
		ui = {
			size = {
				width = 0.8,
				height = 0.7,
			},
			border = "rounded",
			icons = {
				cmd = " ",
				config = "",
				event = "כּ",
				ft = "",
				init = "◎",
				import = "󰜫",
				keys = "󰌨",
				lazy = "怠 ",
				loaded = "●",
				not_loaded = "○",
				plugin = "󰏗",
				runtime = " ",
				source = " ",
				start = "",
				task = "✔ ",
				list = {
					"●",
					"➜",
					"★",
					"‒",
				},
			},
		},
	})
end

return M
