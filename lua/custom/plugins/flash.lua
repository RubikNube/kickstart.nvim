return {
    'folke/flash.nvim',
    opts = { modes = { char = { enabled = false } } },
    keys = {
        {
            '<leader>j',
            function() require('flash').jump() end,
            mode = { 'n', 'x', 'o' },
            desc = 'Flash jump',
        },
        {
            '<leader>J',
            function() require('flash').treesitter() end,
            mode = { 'n', 'x', 'o' },
            desc = 'Flash Treesitter selection',
        },
    },
}
