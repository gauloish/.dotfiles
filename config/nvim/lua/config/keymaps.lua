--- Core editor keymaps independent of external plugins.

-- Window navigation
vim.keymap.set("n", "<A-h>", "<C-w>h", { silent = true, desc = "Move to left window" })
vim.keymap.set("n", "<A-j>", "<C-w>j", { silent = true, desc = "Move to lower window" })
vim.keymap.set("n", "<A-k>", "<C-w>k", { silent = true, desc = "Move to upper window" })
vim.keymap.set("n", "<A-l>", "<C-w>l", { silent = true, desc = "Move to right window" })

-- Clear search highlight with <Esc> in Normal mode
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<cr>", { silent = true, desc = "Clear search highlight" })

-- Keep visual selection active while indenting
vim.keymap.set("v", "<", "<gv", { silent = true, desc = "Outdent selection" })
vim.keymap.set("v", ">", ">gv", { silent = true, desc = "Indent selection" })

-- Diagnostic helpers complementing Neovim's native [d, ]d, [D, ]D, and <C-w>d
vim.keymap.set("n", "<leader>xd", vim.diagnostic.open_float, { silent = true, desc = "Show line diagnostics" })
vim.keymap.set("n", "<leader>xl", vim.diagnostic.setloclist, { silent = true, desc = "Buffer diagnostics to loclist" })
vim.keymap.set("n", "<leader>xq", vim.diagnostic.setqflist, { silent = true, desc = "Diagnostics to quickfix" })

-- Built-in Neovim 0.12/0.13 Undotree visualizer
vim.keymap.set("n", "<leader>uu", function()
	vim.cmd.packadd("nvim.undotree")
	vim.cmd("Undotree")
end, { silent = true, desc = "Toggle built-in Undotree" })

-- Toggle native LSP inlay hints for the current buffer
vim.keymap.set("n", "<leader>uh", function()
	local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
	vim.lsp.inlay_hint.enable(not enabled, { bufnr = 0 })
	vim.notify("Inlay hints " .. (enabled and "disabled" or "enabled"), vim.log.levels.INFO)
end, { silent = true, desc = "Toggle LSP inlay hints" })

-- Toggle global auto-format on save (conform.nvim)
vim.keymap.set("n", "<leader>uf", function()
	vim.g.disable_autoformat = not vim.g.disable_autoformat
	vim.notify(
		"Format on save " .. (vim.g.disable_autoformat and "disabled" or "enabled"),
		vim.log.levels.INFO
	)
end, { silent = true, desc = "Toggle format on save" })
