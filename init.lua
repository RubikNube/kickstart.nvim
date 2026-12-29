-- Set leaders before defining any mappings or loading plugins.
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

require 'custom.keymaps'
require 'custom.options'
require 'custom.autocmds'
require 'custom.lazy'
