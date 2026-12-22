--- Core Neovim options and leader key definitions.

-- Leader keys must be set before lazy.nvim initializes plugin keymaps.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Line numbers and UI layout
vim.opt.termguicolors = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = false
vim.opt.cursorcolumn = false
vim.opt.showmode = false
vim.opt.signcolumn = "yes:2"
vim.opt.laststatus = 3
vim.opt.winborder = "rounded"
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8

-- Folding defaults compatible with nvim-ufo
vim.opt.foldcolumn = "1"
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.foldenable = true
vim.opt.fillchars = {
	eob = " ",
	fold = " ",
	foldopen = "",
	foldsep = " ",
	foldclose = "",
}

-- Splits
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Indentation defaults (4 spaces)
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.autoindent = true
vim.opt.smartindent = true

-- Search behavior
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Responsiveness, persistence, sessions, and clipboard
vim.opt.timeout = true
vim.opt.timeoutlen = 300
vim.opt.updatetime = 250
vim.opt.undofile = true
vim.opt.confirm = true
vim.opt.clipboard = "unnamedplus"
vim.opt.completeopt = { "menu", "menuone", "noselect" }
vim.opt.sessionoptions = { "buffers", "curdir", "folds", "globals", "help", "tabpages", "winsize" }
