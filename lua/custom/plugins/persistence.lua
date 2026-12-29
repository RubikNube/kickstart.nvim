return {
    'folke/persistence.nvim',
    event = 'BufReadPre',
    opts = {},
    keys = {
        { '<leader>qs', function() require('persistence').load() end, desc = 'Restore directory session' },
        { '<leader>qS', function() require('persistence').select() end, desc = 'Select session' },
        { '<leader>qr', function() require('persistence').load { last = true } end, desc = 'Restore last session' },
    },
}
