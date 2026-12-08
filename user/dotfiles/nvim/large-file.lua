-- Basic Neovim configuration for large files

vim.o.number = true
vim.o.relativenumber = false
vim.o.wrap = true
vim.o.swapfile = false
vim.o.backup = false
vim.o.writebackup = false
vim.o.undofile = false

vim.o.title = true
vim.o.confirm = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.scrolloff = 15
vim.o.cursorline = true

-- Keep syntax highlighting off for performance
-- vim.cmd 'syntax off'
-- vim.o.filetype = 'off'

GH = function(x) return 'https://github.com/' .. x end

vim.pack.add { GH 'folke/tokyonight.nvim' }
require('tokyonight').setup {
  styles = {
    comments = { italic = false },
  },
}
vim.cmd.colorscheme 'tokyonight-moon'
