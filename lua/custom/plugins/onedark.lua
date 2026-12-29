return {
    'navarasu/onedark.nvim',
    priority = 1002,
    config = function()
        require('onedark').setup {
            style = 'darker',
        }
        vim.cmd.colorscheme 'onedark'
    end,
}
