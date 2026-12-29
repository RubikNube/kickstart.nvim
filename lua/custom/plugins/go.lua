return {
    'ray-x/go.nvim',
    ft = { 'go', 'gomod', 'gowork', 'gotmpl' },
    dependencies = {
        -- Go tools
        'ray-x/guihua.lua',
        'nvim-lua/plenary.nvim',
        'nvim-treesitter/nvim-treesitter',
        'neovim/nvim-lspconfig',
        'williamboman/mason.nvim',
        'williamboman/mason-lspconfig.nvim',
    },
    opts = {
        lsp_cfg = true, -- Enable LSP configuration
    },
}
