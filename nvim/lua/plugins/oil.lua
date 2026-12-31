return {
	"stevearc/oil.nvim",
	opts = {
		default_file_explorer = true,
		columns = {
			"icon",
			"permissions",
			"size",
			"mtime",
		},
		view_options = {
			show_hidden = true,
		},
	},
	dependencies = { { "nvim-mini/mini.icons", opts = {} } },
	lazy = false,
	config = function(_, opts)
		local oil = require("oil")
		oil.setup(opts)
		vim.keymap.set("n", "<leader>pv", oil.open)
		vim.keymap.set("n", "<leader>yp", function()
			local entry = oil.get_cursor_entry()
			local dir = oil.get_current_dir()
			if not entry or not dir then
				return
			end
			local relpath = vim.fn.fnamemodify(dir, ":.")
			local filepath = relpath .. entry.name
			vim.fn.setreg("+", filepath)
			print("Copied to clipboard:", filepath)
		end, { desc = "Yank relative path" })

		vim.keymap.set("n", "<C-f>", function()
			local current = oil.get_current_dir() or vim.fn.getcwd()
			local default = vim.fn.fnamemodify(current, ":~:.")
			if default == "" then
				default = "./"
			end
			if not default:match("/$") then
				default = default .. "/"
			end

			vim.ui.input({
				prompt = "Go to: ",
				default = default,
				completion = "file",
			}, function(input)
				if not input or input == "" then
					return
				end
				local path = vim.fn.fnamemodify(vim.fn.expand(input), ":p")

				if vim.fn.isdirectory(path) == 1 then
					oil.open(path)
				elseif vim.fn.filereadable(path) == 1 then
					vim.cmd.edit(vim.fn.fnameescape(path))
				else
					vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
					vim.cmd.edit(vim.fn.fnameescape(path))
				end
			end)
		end)
	end,
}
