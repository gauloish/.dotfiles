--- Classic sidebar file explorer (nvim-tree.lua) with adaptive width, custom keymaps, and Git/LSP status.

--- Register user keymaps inside an attached NvimTree buffer.
---@param bufnr integer Buffer handle of the NvimTree sidebar.
local function on_attach(bufnr)
	local api = require("nvim-tree.api")

	--- Bind a Normal-mode buffer-local mapping in NvimTree.
	---@param lhs string Key sequence.
	---@param rhs fun() NvimTree API action callback.
	---@param desc string Description shown in help/which-key.
	local function map(lhs, rhs, desc)
		vim.keymap.set("n", lhs, rhs, {
			buf = bufnr,
			silent = true,
			nowait = true,
			noremap = true,
			desc = "nvim-tree: " .. desc,
		})
	end

	map("<CR>", api.node.open.edit, "Open")
	map("<Tab>", api.node.open.preview, "Open preview")
	map("<BS>", api.node.navigate.parent_close, "Close parent directory")
	map("<", api.tree.change_root_to_parent, "Up directory root")
	map(">", api.tree.change_root_to_node, "CD into directory")
	map("H", api.node.navigate.sibling.first, "First sibling")
	map("K", api.node.navigate.sibling.first, "First sibling")
	map("J", api.node.navigate.sibling.last, "Last sibling")
	map("L", api.node.navigate.sibling.last, "Last sibling")
	map("a", api.fs.create, "Create file or directory")
	map("d", api.fs.remove, "Delete")
	map("c", api.fs.cut, "Cut")
	map("y", api.fs.copy.node, "Copy")
	map("p", api.fs.paste, "Paste")
	map("r", api.fs.rename, "Rename")
	map("<C-n>", api.fs.copy.filename, "Copy filename")
	map("<C-p>", api.fs.copy.relative_path, "Copy relative path")
	map("<C-a>", api.fs.copy.absolute_path, "Copy absolute path")
	map("<C-v>", api.node.open.vertical, "Open in vertical split")
	map("<C-h>", api.node.open.horizontal, "Open in horizontal split")
	map("<C-r>", api.tree.reload, "Refresh tree")
	map("s", api.node.run.system, "Open with system application")
	map("m", api.tree.toggle_help, "Toggle help")
end

---@type LazySpec
return {
	"nvim-tree/nvim-tree.lua",
	cmd = { "NvimTreeToggle", "NvimTreeFocus", "NvimTreeFindFile", "NvimTreeCollapse" },
	dependencies = { "nvim-tree/nvim-web-devicons" },
	keys = {
		{ "<leader>e", "<cmd>NvimTreeToggle<cr>", desc = "Toggle file explorer (nvim-tree)" },
		{ "<A-e>", "<cmd>NvimTreeToggle<cr>", desc = "Toggle file explorer (nvim-tree)" },
	},
	opts = {
		on_attach = on_attach,
		-- Keep netrw/directory handling delegated to oil.nvim (`-` and `nvim .`).
		disable_netrw = false,
		hijack_netrw = false,
		hijack_cursor = true,
		sync_root_with_cwd = true,
		diagnostics = {
			enable = true,
			show_on_dirs = true,
			icons = {
				hint = "",
				info = "",
				warning = "",
				error = "",
			},
		},
		update_focused_file = {
			enable = true,
			update_root = {
				enable = false,
			},
		},
		view = {
			side = "left",
			cursorline = true,
			-- Native adaptive width replaces the legacy custom resize() autocmd.
			width = {
				min = 32,
				max = 50,
				padding = 2,
			},
		},
		renderer = {
			root_folder_label = ":t",
			indent_markers = {
				enable = true,
			},
			icons = {
				web_devicons = {
					file = { enable = true, color = false },
					folder = { enable = false, color = false },
				},
				glyphs = {
					default = "",
					symlink = "",
					git = {
						unstaged = "×",
						staged = "+",
						unmerged = "",
						renamed = "~",
						untracked = "*",
						deleted = "-",
						ignored = "•",
					},
					folder = {
						arrow_open = "",
						arrow_closed = "",
						default = "",
						open = "",
						empty = "",
						empty_open = "",
						symlink = "",
						symlink_open = "",
					},
				},
			},
		},
		filters = {
			dotfiles = false,
			git_ignored = false,
			custom = {},
		},
		git = {
			enable = true,
			timeout = 500,
		},
	},
}
