vim.keymap.set("n", "<leader>bx", "<cmd>e ~/temp.md<cr>", { desc = "Open scratch buffer", remap = true })

-- buffer cycling is on <A-h>/<A-l> (bufferline.lua)
vim.keymap.del("n", "H")
vim.keymap.del("n", "L")

-- floating terminal
vim.keymap.set("n", "<leader>T", function() Snacks.terminal() end, { desc = "Terminal (cwd)", remap = true })
vim.keymap.set("n", "<leader>t", function() Snacks.terminal(nil, { cwd = LazyVim.root() }) end, { desc = "Terminal (Root Dir)", remap = true })
