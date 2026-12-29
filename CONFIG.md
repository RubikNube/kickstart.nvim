# Neovim configuration

`init.lua` sets both leaders to Space, then loads global keymaps, options,
autocommands and lazy.nvim in that order. Keep plugin calls in callbacks
when defining global mappings so they run after the plugin manager is ready.

## Where to make changes

Paths in the table are relative to `lua/custom/`.

| Change | Module |
| --- | --- |
| Global shortcuts, editor settings, yank highlighting | `keymaps.lua`, `options.lua`, `autocmds.lua` |
| Bootstrap, plugin imports and lazy.nvim UI | `lazy.lua` |
| WhichKey groups and Telescope searches | `plugins/which-key.lua`, `plugins/telescope.lua` |
| Git gutter signs and buffer-local hunk actions | `plugins/gitsigns.lua` |
| Completion sources and formatting on save | `plugins/completion.lua`, `plugins/formatting.lua` |
| Mini modules and syntax parsers | `plugins/mini.lua`, `plugins/treesitter.lua` |
| LSP dependencies and Lua development support | `plugins/lsp.lua` |
| Server names and language-specific settings | `lsp/servers.lua` |
| Mason tools, capabilities, attachment checks and highlighting | `lsp/init.lua` |
| Buffer-local language actions | `lsp/keymaps.lua` |

Add a plugin by returning its lazy.nvim specification from a file in
`plugins/`. The directory is imported automatically. Small declarations
without configuration live in `plugins/init.lua`. Debugging, indentation
guides, linting, autopairs and Neo-tree still use `lua/kickstart/plugins/`.

## Adding a language server

Add its nvim-lspconfig name and settings to the table in `lsp/servers.lua`.
The shared setup registers each server with Mason's tool installer, merges
completion capabilities and calls `vim.lsp.enable`. Check for a separate
language plugin first. For example, `plugins/go.lua` configures Go LSP support.

Restart Neovim in a project and open an existing source file. Check
`:checkhealth vim.lsp` for attached clients, `:ConformInfo` for formatters
and `:Lazy profile` for loading behavior. Use `:verbose nmap <leader>ca`
to check the buffer-local code action mapping.
