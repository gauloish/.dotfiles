--- High-performance insert and cmdline completion powered by blink.cmp and native `vim.snippet`.

---@type LazySpec
return {
	"saghen/blink.cmp",
	version = "1.*",
	event = { "InsertEnter", "CmdlineEnter" },
	dependencies = {
		"rafamadriz/friendly-snippets",
	},
	---@module 'blink.cmp'
	---@type blink.cmp.Config
	opts = {
		keymap = {
			preset = "none",
			["<CR>"] = { "accept", "fallback" },
			["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
			["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
			["<A-s>"] = { "snippet_forward", "fallback" },
			["<A-a>"] = { "snippet_backward", "fallback" },
			["<C-j>"] = { "scroll_documentation_down", "fallback" },
			["<C-k>"] = { "scroll_documentation_up", "fallback" },
			["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
			["<C-e>"] = { "hide", "fallback" },
		},
		appearance = {
			nerd_font_variant = "mono",
			kind_icons = {
				Class = "󰜫",
				Color = "󰀽",
				Constant = "󰏿",
				Constructor = "󰆧",
				Enum = "󰁀",
				EnumMember = "",
				Event = "כּ",
				Field = "",
				File = "",
				Folder = "",
				Function = "󰆧",
				Interface = "",
				Keyword = "▢",
				Method = "󰏗",
				Module = "",
				Operator = "◎",
				Property = "",
				Reference = "󰌹",
				Snippet = "",
				Struct = "󰌨",
				Text = "",
				TypeParameter = "",
				Unit = "󰘧",
				Value = "󰂡",
				Variable = "󰀫",
			},
		},
		completion = {
			list = {
				selection = {
					preselect = false,
					auto_insert = false,
				},
			},
			accept = {
				auto_brackets = { enabled = true },
			},
			menu = {
				border = "rounded",
				draw = {
					columns = {
						{ "kind_icon" },
						{ "label", "label_description", gap = 1 },
						{ "source_name" },
					},
				},
			},
			documentation = {
				auto_show = true,
				auto_show_delay_ms = 200,
				window = {
					border = "rounded",
				},
			},
			ghost_text = {
				enabled = true,
			},
		},
		signature = {
			enabled = true,
			window = {
				border = "rounded",
			},
		},
		sources = {
			default = { "lazydev", "lsp", "path", "snippets", "buffer" },
			per_filetype = {
				sql = { "dadbod", "snippets", "buffer" },
				mysql = { "dadbod", "snippets", "buffer" },
				plsql = { "dadbod", "snippets", "buffer" },
				codecompanion = { "codecompanion", "path", "buffer" },
			},
			providers = {
				lazydev = {
					name = "LazyDev",
					module = "lazydev.integrations.blink",
					score_offset = 100,
				},
				dadbod = {
					name = "Dadbod",
					module = "vim_dadbod_completion.blink",
				},
			},
		},
		cmdline = {
			enabled = true,
			keymap = {
				preset = "inherit",
			},
			completion = {
				menu = {
					auto_show = true,
				},
				list = {
					selection = {
						preselect = false,
						auto_insert = true,
					},
				},
			},
		},
		fuzzy = {
			implementation = "prefer_rust_with_warning",
		},
	},
}
