--- High-performance LSP and Tree-sitter code folding with fold counts and floating previews.

--- Build virtual text displaying folded line counts at the end of closed folds.
---@param virt_text table[] Existing virtual text chunks for the fold header line.
---@param lnum integer Starting line number of the fold (1-based).
---@param end_lnum integer Ending line number of the fold (1-based).
---@param width integer Available window width in screen cells.
---@param truncate fun(str: string, width: integer): string Truncation helper provided by nvim-ufo.
---@return table[] formatted Virtual text chunks with appended fold line count suffix.
local function fold_virt_text_handler(virt_text, lnum, end_lnum, width, truncate)
	local result = {}
	local suffix = (" 󰁂 %d "):format(end_lnum - lnum)
	local suf_width = vim.fn.strdisplaywidth(suffix)
	local target_width = width - suf_width
	local cur_width = 0

	for _, chunk in ipairs(virt_text) do
		local chunk_text = chunk[1]
		local chunk_width = vim.fn.strdisplaywidth(chunk_text)
		if target_width > cur_width + chunk_width then
			table.insert(result, chunk)
		else
			chunk_text = truncate(chunk_text, target_width - cur_width)
			local hl_group = chunk[2]
			table.insert(result, { chunk_text, hl_group })
			chunk_width = vim.fn.strdisplaywidth(chunk_text)
			if cur_width + chunk_width < target_width then
				suffix = suffix .. (" "):rep(target_width - cur_width - chunk_width)
			end
			break
		end
		cur_width = cur_width + chunk_width
	end

	table.insert(result, { suffix, "UfoFoldedEllipsis" })
	return result
end

---@type LazySpec
return {
	"kevinhwang91/nvim-ufo",
	event = "BufReadPost",
	dependencies = { "kevinhwang91/promise-async" },
	config = function()
		local ufo = require("ufo")

		ufo.setup({
			fold_virt_text_handler = fold_virt_text_handler,
			provider_selector = function(_, filetype, buftype)
				if buftype ~= "" or filetype == "gitcommit" or filetype == "gitrebase" then
					return ""
				end
				return { "lsp", "indent" }
			end,
			preview = {
				win_config = {
					border = "rounded",
					winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder",
					maxheight = 20,
				},
			},
		})

		vim.keymap.set("n", "zR", ufo.openAllFolds, { desc = "Open all folds" })
		vim.keymap.set("n", "zM", ufo.closeAllFolds, { desc = "Close all folds" })
		vim.keymap.set("n", "zr", ufo.openFoldsExceptKinds, { desc = "Fold less" })
		vim.keymap.set("n", "zm", ufo.closeFoldsWith, { desc = "Fold more" })
		vim.keymap.set("n", "K", function()
			local winid = ufo.peekFoldedLinesUnderCursor()
			if not winid then
				vim.lsp.buf.hover()
			end
		end, { desc = "Peek folded lines or LSP hover" })
	end,
}
