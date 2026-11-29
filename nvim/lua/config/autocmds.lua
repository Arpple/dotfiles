vim.api.nvim_create_autocmd({ "VimLeave" }, {
  callback = function()
    vim.cmd('set guicursor= | call chansend(v:stderr, "\x1b[ q")')
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "text" },
  callback = function()
    vim.opt_local.spell = false
  end,
})

vim.api.nvim_create_autocmd('BufWritePre', {
  group = vim.api.nvim_create_augroup('TrimTrailingWhitespace', { clear = true }),
  callback = function()
    local curpos = vim.api.nvim_win_get_cursor(0)
    vim.cmd([[keeppatterns %s/\s\+$//e]])
    vim.api.nvim_win_set_cursor(0, curpos)
  end,
  desc = 'Trim trailing whitespaces on save',
})
