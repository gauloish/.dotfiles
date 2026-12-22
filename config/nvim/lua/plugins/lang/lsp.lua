--- Native Neovim 0.11+ LSP configuration (`vim.lsp.config` / `vim.lsp.enable`), diagnostics, and lazydev.

---@type string[]
local LSP_FILETYPES = {
	"python",
	"lua",
	"c",
	"cpp",
	"sh",
	"bash",
	"json",
	"jsonc",
	"yaml",
	"toml",
	"markdown",
	"typescript",
	"typescriptreact",
	"javascript",
	"javascriptreact",
	"html",
	"css",
}

---@type LazySpec[]
return {
	{
		"folke/lazydev.nvim",
		ft = "lua",
		---@module 'lazydev'
		---@type lazydev.Config
		opts = {
			library = {
				{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
			},
		},
	},
	{
		"neovim/nvim-lspconfig",
		ft = LSP_FILETYPES,
		dependencies = {
			"saghen/blink.cmp",
			"mason-org/mason-lspconfig.nvim",
		},
		config = function()
			-- Configure diagnostics without legacy `vim.diagnostic.disable()` autocmds.
			vim.diagnostic.config({
				severity_sort = true,
				update_in_insert = false,
				virtual_text = {
					prefix = "●",
				},
				float = {
					border = "rounded",
					source = true,
				},
				signs = {
					text = {
						[vim.diagnostic.severity.ERROR] = "",
						[vim.diagnostic.severity.WARN] = "",
						[vim.diagnostic.severity.HINT] = "",
						[vim.diagnostic.severity.INFO] = "",
					},
					priority = 1,
				},
			})

			local ok_blink, blink = pcall(require, "blink.cmp")
			if ok_blink then
				vim.lsp.config("*", {
					capabilities = blink.get_lsp_capabilities(),
				})
			end

			vim.lsp.config("lua_ls", {
				settings = {
					Lua = {
						runtime = { version = "LuaJIT" },
						telemetry = { enable = false },
					},
				},
			})

			vim.lsp.config("basedpyright", {
				settings = {
					basedpyright = {
						analysis = {
							typeCheckingMode = "standard",
							autoImportCompletions = true,
						},
					},
				},
			})

			vim.lsp.config("ruff", {
				on_attach = function(client)
					-- Delegate hover documentation to basedpyright to avoid duplicate popups.
					client.server_capabilities.hoverProvider = false
				end,
			})

			vim.lsp.config("clangd", {
				cmd = { "clangd", "--background-index", "--clang-tidy" },
			})

			-- Enable system-installed ruff immediately even before Mason completes.
			if vim.fn.executable("ruff") == 1 then
				vim.lsp.enable("ruff")
			end

			-- Complement Neovim's native LSP mappings (grn, gra, grr, gri, grt, gO, K, <C-s>).
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("DotfilesLspAttach", { clear = true }),
				desc = "Attach buffer-local navigation mappings and client capability tweaks",
				callback = function(ev)
					local client = vim.lsp.get_client_by_id(ev.data.client_id)
					if client and client.name == "basedpyright" then
						-- Let conform.nvim + ruff handle Python formatting exclusively.
						client.server_capabilities.documentFormattingProvider = false
						client.server_capabilities.documentRangeFormattingProvider = false
					end

					vim.keymap.set("n", "gd", vim.lsp.buf.definition, {
						buf = ev.buf,
						silent = true,
						desc = "Go to definition",
					})
					vim.keymap.set("n", "gD", vim.lsp.buf.declaration, {
						buf = ev.buf,
						silent = true,
						desc = "Go to declaration",
					})
				end,
			})

			-- Enable Mason-installed LSP servers only after capabilities, configs, and LspAttach are ready.
			require("mason-lspconfig").setup({
				automatic_enable = true,
			})
		end,
	},
}
