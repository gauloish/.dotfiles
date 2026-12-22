--- Native Neovim 0.11+ LSP configuration (`vim.lsp.config` / `vim.lsp.enable`),
--- SchemaStore integration, inlay hints, folding capabilities, diagnostics, and lazydev.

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
		"b0o/SchemaStore.nvim",
		lazy = true,
	},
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
			"b0o/SchemaStore.nvim",
			"mason-org/mason-lspconfig.nvim",
		},
		config = function()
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

			local capabilities = vim.lsp.protocol.make_client_capabilities()
			local ok_blink, blink = pcall(require, "blink.cmp")
			if ok_blink then
				capabilities = blink.get_lsp_capabilities(capabilities)
			end
			-- Required by nvim-ufo to leverage LSP-backed folding ranges.
			capabilities.textDocument.foldingRange = {
				dynamicRegistration = false,
				lineFoldingOnly = true,
			}

			vim.lsp.config("*", {
				capabilities = capabilities,
			})

			vim.lsp.config("lua_ls", {
				settings = {
					Lua = {
						runtime = { version = "LuaJIT" },
						hint = { enable = true },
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
							autoSearchPaths = true,
							useLibraryCodeForTypes = true,
							inlayHints = {
								variableTypes = true,
								callArgumentNames = true,
								functionReturnTypes = true,
								genericTypes = true,
							},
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

			local ok_schemastore, schemastore = pcall(require, "schemastore")
			if ok_schemastore then
				vim.lsp.config("jsonls", {
					settings = {
						json = {
							schemas = schemastore.json.schemas(),
							validate = { enable = true },
						},
					},
				})

				vim.lsp.config("yamlls", {
					settings = {
						yaml = {
							schemaStore = {
								enable = false,
								url = "",
							},
							schemas = schemastore.yaml.schemas(),
						},
					},
				})
			end

			vim.lsp.config("vtsls", {
				settings = {
					typescript = {
						inlayHints = {
							parameterNames = { enabled = "literals" },
							parameterTypes = { enabled = true },
							variableTypes = { enabled = false },
							propertyDeclarationTypes = { enabled = true },
							functionLikeReturnTypes = { enabled = true },
						},
					},
					javascript = {
						inlayHints = {
							parameterNames = { enabled = "literals" },
							parameterTypes = { enabled = true },
							functionLikeReturnTypes = { enabled = true },
						},
					},
				},
			})

			-- Enable system-installed ruff immediately even before Mason completes.
			if vim.fn.executable("ruff") == 1 then
				vim.lsp.enable("ruff")
			end

			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("DotfilesLspAttach", { clear = true }),
				desc = "Attach buffer-local navigation mappings and client capability tweaks",
				callback = function(ev)
					local client = vim.lsp.get_client_by_id(ev.data.client_id)
					if client and client.name == "basedpyright" then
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

			require("mason-lspconfig").setup({
				automatic_enable = true,
			})
		end,
	},
}
