local M = {}

function M.setup()
    local servers = vim.deepcopy(require 'custom.lsp.servers')
    local set_keymaps = require 'custom.lsp.keymaps'

    vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
        callback = function(event)
            -- Only configure LSP keymaps/autocmds for buffers that map to a local file.
            local ok, uri = pcall(vim.uri_from_bufnr, event.buf)
            if not ok or type(uri) ~= 'string' then
                return
            end
            -- Only accept file:// URIs and existing files on disk (prevents git://, diff://, etc).
            if not uri:match '^file://' then
                return
            end
            local fname = vim.uri_to_fname(uri)
            if fname == '' or vim.loop.fs_stat(fname) == nil then
                return
            end

            local client = vim.lsp.get_client_by_id(event.data.client_id)
            local caps = client and client.server_capabilities or {}
            set_keymaps(event.buf, caps)
            if client and caps.documentHighlightProvider then
                local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
                vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
                    buffer = event.buf,
                    group = highlight_augroup,
                    callback = function()
                        vim.lsp.buf.document_highlight()
                    end,
                })

                vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
                    buffer = event.buf,
                    group = highlight_augroup,
                    callback = function()
                        vim.lsp.buf.clear_references()
                    end,
                })

                vim.api.nvim_create_autocmd('LspDetach', {
                    group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
                    callback = function(event2)
                        vim.lsp.buf.clear_references()
                        vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
                    end,
                })
            end
        end,
    })

    local capabilities = vim.lsp.protocol.make_client_capabilities()
    capabilities = vim.tbl_deep_extend('force', capabilities, require('cmp_nvim_lsp').default_capabilities())

    local ensure_installed = vim.tbl_keys(servers or {})
    vim.list_extend(ensure_installed, {
        'stylua', -- Used to format Lua code
        'prettier',
        'goimports',
    })
    require('mason-tool-installer').setup { ensure_installed = ensure_installed }

    -- mason-lspconfig v2 uses Neovim's native LSP API instead of setup handlers.
    for server_name, server in pairs(servers) do
        server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})

        -- Prevent file-only servers from attaching to virtual buffers.
        local user_on_attach = server.on_attach
        server.on_attach = function(client, bufnr)
            local ok, uri = pcall(vim.uri_from_bufnr, bufnr)
            if not ok or type(uri) ~= 'string' or not uri:match '^file://' then
                vim.lsp.buf_detach_client(bufnr, client.id)
                return
            end
            if user_on_attach then
                user_on_attach(client, bufnr)
            end
        end

        vim.lsp.config(server_name, server)
    end

    require('mason-lspconfig').setup { automatic_enable = false }
    for server_name in pairs(servers) do
        vim.lsp.enable(server_name)
    end
end

return M
