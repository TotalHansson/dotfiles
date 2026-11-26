local M = {}

function M.ignore_word(path, lint)
	local word = vim.fn.expand("<cword>")
	local cursor = vim.api.nvim_win_get_cursor(0)
	for _, diagnostic in ipairs(vim.diagnostic.get(0, { lnum = cursor[1] - 1 })) do
		if
			diagnostic.source == "cspell"
			and cursor[2] >= diagnostic.col
			and cursor[2] < (diagnostic.end_col or diagnostic.col)
		then
			word = vim.api.nvim_get_current_line():sub(diagnostic.col + 1, diagnostic.end_col)
			break
		end
	end
	if word == "" then
		return
	end

	local ok, err = pcall(function()
		local config = vim.json.decode(table.concat(vim.fn.readfile(path), "\n"))
		assert(type(config) == "table", "Expected a JSON object")
		config.words = config.words or {}
		assert(type(config.words) == "table" and vim.islist(config.words), "Expected words to be an array")
		if not vim.tbl_contains(config.words, word) then
			table.insert(config.words, word)
			table.sort(config.words)
			assert(vim.fn.writefile({ vim.json.encode(config) }, path) == 0, "Could not write " .. path)
		end
	end)
	if not ok then
		vim.notify("CSpell: " .. tostring(err), vim.log.levels.ERROR)
		return
	end

	lint.try_lint("cspell")
	vim.notify("CSpell: ignoring " .. word)
end

return M

