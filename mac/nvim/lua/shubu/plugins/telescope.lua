return {
	"nvim-telescope/telescope.nvim",
	event = "VimEnter",
	dependencies = {
		"nvim-lua/plenary.nvim",
		{
			"nvim-telescope/telescope-fzf-native.nvim",
			build = "make",
			cond = function()
				return vim.fn.executable("make") == 1
			end,
		},
		{ "nvim-telescope/telescope-ui-select.nvim" },
		"folke/todo-comments.nvim",
	},
	config = function()
		local actions = require("telescope.actions")

		require("telescope").setup({
			defaults = {
				mappings = {
					i = {
						["<C-j>"] = actions.move_selection_next,
						["<C-k>"] = actions.move_selection_previous,

						-- Alt splits - the same chord nvim-tree takes, and the whole
						-- reason this pair earns its place: unlike the bare \ and -
						-- in the normal-mode table below, a chord survives insert
						-- mode, so a file can be sent to a split without first
						-- leaving the prompt and losing the query.
						--
						-- Option acts as Alt because ghostty/modules/window.config
						-- sets macos-option-as-alt = true; without it macOS composes
						-- Option+\ and Option+- into punctuation and these never fire.
						["<M-Bslash>"] = actions.select_vertical,
						["<M-->"] = actions.select_horizontal,
					},
					n = {
						["j"] = actions.move_selection_next,
						["k"] = actions.move_selection_previous,

						-- The chord pair again, so it works whichever mode the picker
						-- happens to be in.
						["<M-Bslash>"] = actions.select_vertical,
						["<M-->"] = actions.select_horizontal,

						-- Open the selection in a split, on the same two keys that
						-- split a pane in WezTerm and tmux: the backslash is a
						-- vertical divider, so the file lands beside this window;
						-- the dash is a horizontal one, so it lands below.
						--
						-- Only the keys line up - the words are inverted. Telescope
						-- follows Vim, where "vertical" means :vnew and puts the new
						-- window beside you; WezTerm calls that same layout
						-- SplitHorizontal (win/wezterm/wezterm.lua has the matching
						-- note).
						--
						-- Normal mode only, and it has to be: the prompt opens in
						-- insert mode, where \ and - are characters being typed into
						-- the query and cannot be taken away. <C-v> and <C-x> stay
						-- bound in both modes, so splitting without first leaving
						-- the prompt still works.
						["\\"] = actions.select_vertical,
						["-"] = actions.select_horizontal,
					},
				},
			},
			extensions = {
				["ui-select"] = {
					require("telescope.themes").get_dropdown(),
				},
			},
		})

		pcall(require("telescope").load_extension, "fzf")
		pcall(require("telescope").load_extension, "ui-select")

		local builtin = require("telescope.builtin")

		-- Search group
		vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Find files" })
		vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Live grep" })
		vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Buffers" })
		vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Help tags" })
		vim.keymap.set("n", "<leader>fw", builtin.grep_string, { desc = "Grep current word" })
		vim.keymap.set("n", "<leader>fd", builtin.diagnostics, { desc = "Diagnostics" })
		vim.keymap.set("n", "<leader>fr", builtin.resume, { desc = "Resume" })
		vim.keymap.set("n", "<leader>f.", builtin.oldfiles, { desc = "Recent files" })
		vim.keymap.set("n", "<leader>f/", function()
			builtin.current_buffer_fuzzy_find(require("telescope.themes").get_dropdown({
				winblend = 10,
				previewer = false,
			}))
		end, { desc = "Fuzzy find in buffer" })
		vim.keymap.set("n", "<leader>ft", "<cmd>TodoTelescope<cr>", { desc = "Find todos" })
		vim.keymap.set("n", "<leader>fn", function()
			builtin.find_files({ cwd = vim.fn.stdpath("config") })
		end, { desc = "Neovim config files" })
	end,
}
