vim.opt.background = 'dark'
vim.g.colors_name = 'arplette'

-- clear cache so edits are picked up without restarting
package.loaded['lush_theme.arplette'] = nil
require('lush')(require('lush_theme.arplette'))
