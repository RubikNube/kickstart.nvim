return {
    clangd = {},
    rust_analyzer = {
        settings = {
            ['rust-analyzer'] = {
                check = { command = 'clippy' },
            },
        },
    },

    lua_ls = {
        settings = {
            Lua = {
                completion = {
                    callSnippet = 'Replace',
                },
            },
        },
    },
    angularls = {},
}
