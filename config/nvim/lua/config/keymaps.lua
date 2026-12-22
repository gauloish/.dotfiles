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
