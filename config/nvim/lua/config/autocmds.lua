--- Core editor autocommands, including Git editor ergonomics and yank feedback.

local augroup = vim.api.nvim_create_augroup("DotfilesCore", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
	group = augroup,
	desc = "Briefly highlight yanked text",
	callback = function()
		local highlight_fn = vim.hl and (vim.hl.hl_op or vim.hl.on_yank)
		if highlight_fn then
			highlight_fn({ timeout = 200 })
		end
	end,
})

vim.api.nvim_create_autocmd("VimResized", {
	group = augroup,
	desc = "Equalize window splits on terminal resize",
	callback = function()
		local current_tab = vim.api.nvim_get_current_tabpage()
		vim.cmd("tabdo wincmd =")
		vim.api.nvim_set_current_tabpage(current_tab)
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	group = augroup,
	pattern = { "gitcommit", "gitrebase" },
	desc = "Configure wrapping, rulers, and spelling for Git commit and rebase buffers",
	callback = function(ev)
		vim.opt_local.wrap = true
		vim.opt_local.spell = true
		vim.opt_local.textwidth = 72
		vim.opt_local.colorcolumn = "72"

		if ev.match == "gitcommit" then
			vim.api.nvim_win_set_cursor(0, { 1, 0 })
		end
	end,
})

vim.api.nvim_create_autocmd("BufReadPost", {
	group = augroup,
	desc = "Restore last cursor position for normal files",
	callback = function(ev)
		local excluded = { gitcommit = true, gitrebase = true, svn = true, hgcommit = true }
		if excluded[vim.bo[ev.buf].filetype] then
			return
		end

		local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
		local line_count = vim.api.nvim_buf_line_count(ev.buf)
		if mark[1] > 0 and mark[1] <= line_count then
			pcall(vim.api.nvim_win_set_cursor, 0, mark)
		end
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	group = augroup,
	pattern = { "help", "qf", "checkhealth", "lspinfo", "man", "notify" },
	desc = "Close transient utility buffers with q",
	callback = function(ev)
		vim.bo[ev.buf].buflisted = false
		vim.keymap.set("n", "q", "<cmd>close<cr>", { buf = ev.buf, silent = true, desc = "Close window" })
	end,
})
