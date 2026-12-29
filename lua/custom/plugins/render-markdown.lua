local filetypes = { 'markdown', 'telekasten' }

return {
    'MeanderingProgrammer/render-markdown.nvim',
    ft = filetypes,
    dependencies = { 'nvim-treesitter/nvim-treesitter', 'nvim-tree/nvim-web-devicons' },
    init = function()
        vim.treesitter.language.register('markdown', 'telekasten')
    end,
    opts = { file_types = filetypes },
    keys = {
        { '<leader>mr', '<cmd>RenderMarkdown buf_toggle<CR>', ft = filetypes, desc = 'Toggle Markdown rendering' },
    },
}
