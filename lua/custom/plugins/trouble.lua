return {
    'folke/trouble.nvim',
    cmd = 'Trouble',
    opts = {},
    keys = {
        { '<leader>xx', '<cmd>Trouble diagnostics toggle<CR>', desc = 'Workspace diagnostics' },
        { '<leader>xX', '<cmd>Trouble diagnostics toggle filter.buf=0<CR>', desc = 'Buffer diagnostics' },
        { '<leader>xq', '<cmd>Trouble qflist toggle<CR>', desc = 'Quickfix list' },
        { '<leader>xl', '<cmd>Trouble loclist toggle<CR>', desc = 'Location list' },
        { '<leader>xs', '<cmd>Trouble symbols toggle<CR>', desc = 'Document symbols' },
    },
}
