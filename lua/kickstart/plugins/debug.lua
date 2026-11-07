-- debug.lua
--
-- Shows how to use the DAP plugin to debug your code.
--
-- Primarily focused on configuring the debugger for Go, but can
-- be extended to other languages as well. That's why it's called
-- kickstart.nvim and not kitchen-sink.nvim ;)

return {
  -- NOTE: Yes, you can install new plugins here!
  'mfussenegger/nvim-dap',
  -- NOTE: And you can specify dependencies as well
  dependencies = {
    -- Creates a beautiful debugger UI
    'rcarriga/nvim-dap-ui',

    -- Required dependency for nvim-dap-ui
    'nvim-neotest/nvim-nio',

    -- Installs the debug adapters for you
    'williamboman/mason.nvim',
    'jay-babu/mason-nvim-dap.nvim',

    -- Add your own debuggers here
    'leoluz/nvim-dap-go',
  },
  keys = {
    { '<leader>dc', function() require('dap').continue() end, desc = 'Debug: Continue' },
    { '<leader>dn', function() require('dap').step_over() end, desc = 'Debug: Step Over' },
    { '<leader>di', function() require('dap').step_into() end, desc = 'Debug: Step Into' },
    { '<leader>do', function() require('dap').step_out() end, desc = 'Debug: Step Out' },
    { '<leader>db', function() require('dap').toggle_breakpoint() end, desc = 'Debug: Toggle Breakpoint' },
    { '<leader>dB', function() require('dap').set_breakpoint(vim.fn.input 'Breakpoint condition: ') end, desc = 'Debug: Conditional Breakpoint' },
    { '<leader>dp', function() require('dap').repl.open() end, desc = 'Debug: Open REPL' },
    { '<leader>dl', function() require('dap').run_last() end, desc = 'Debug: Run Last' },
    { '<leader>du', function() require('dapui').open() end, desc = 'Debug: Open UI' },
    { '<leader>dU', function() require('dapui').close() end, desc = 'Debug: Close UI' },
    -- Basic debugging keymaps, feel free to change to your liking!
    {
      '<F5>',
      function()
        require('dap').continue()
      end,
      desc = 'Debug: Start/Continue',
    },
    {
      '<F1>',
      function()
        require('dap').step_into()
      end,
      desc = 'Debug: Step Into',
    },
    {
      '<F2>',
      function()
        require('dap').step_over()
      end,
      desc = 'Debug: Step Over',
    },
    {
      '<F3>',
      function()
        require('dap').step_out()
      end,
      desc = 'Debug: Step Out',
    },
    {
      '<leader>b',
      function()
        require('dap').toggle_breakpoint()
      end,
      desc = 'Debug: Toggle Breakpoint',
    },
    {
      '<leader>B',
      function()
        require('dap').set_breakpoint(vim.fn.input 'Breakpoint condition: ')
      end,
      desc = 'Debug: Set Breakpoint',
    },
    -- Toggle to see last session result. Without this, you can't see session output in case of unhandled exception.
    {
      '<F7>',
      function()
        require('dapui').toggle()
      end,
      desc = 'Debug: See last session result.',
    },
  },
  config = function()
    local dap = require 'dap'
    local dapui = require 'dapui'

    require('mason-nvim-dap').setup {
      -- Makes a best effort to setup the various debuggers with
      -- reasonable debug configurations
      automatic_installation = true,

      -- You can provide additional configuration to the handlers,
      -- see mason-nvim-dap README for more information
      handlers = {},

      -- You'll need to check that you have the required things installed
      -- online, please don't ask me how to install them :)
      ensure_installed = {
        -- Update this to ensure that you have the debuggers for the langs you want
        'delve',
        'codelldb',
      },
    }

    local function cargo_root()
      local root = vim.fs.root(0, 'Cargo.toml')
      if not root then
        error('Open a Rust file in a Cargo project before debugging')
      end
      return root
    end

    local function cargo_executable(subcommand, target_kind)
      local root = cargo_root()
      local current_file = vim.fs.normalize(vim.api.nvim_buf_get_name(0))
      local command = { 'cargo', subcommand, '--message-format=json' }
      if subcommand == 'test' then
        table.insert(command, '--no-run')
      end
      local result = vim.system(command, {
        cwd = root,
        text = true,
      }):wait()
      if result.code ~= 0 then
        error('cargo ' .. subcommand .. ' failed:\n' .. (result.stderr or ''))
      end

      local executables = {}
      for line in (result.stdout or ''):gmatch('[^\n]+') do
        local ok, message = pcall(vim.json.decode, line)
        -- Cargo uses JSON null for artifacts that have no executable. Neovim
        -- decodes null as vim.NIL, which is truthy but is not a path.
        if ok and type(message) == 'table' and message.reason == 'compiler-artifact'
            and type(message.executable) == 'string' and message.executable ~= ''
            and type(message.target) == 'table'
            and (subcommand ~= 'test' or (type(message.profile) == 'table' and message.profile.test == true)) then
          for _, kind in ipairs(message.target.kind or {}) do
            if not target_kind or kind == target_kind then
              table.insert(executables, {
                name = message.target.name,
                kind = kind,
                source = message.target.src_path,
                path = message.executable,
              })
              break
            end
          end
        end
      end
      if #executables == 0 then
        error('cargo ' .. subcommand .. ' produced no executable')
      end
      if #executables == 1 then
        return executables[1].path
      end

      if subcommand == 'test' then
        -- Integration tests and top-level targets have a matching Cargo source.
        for _, item in ipairs(executables) do
          if type(item.source) == 'string' and vim.fs.normalize(item.source) == current_file then
            return item.path
          end
        end
        -- A module in src/ is normally compiled into the library test target.
        local relative_file = vim.fs.relpath(root, current_file)
        if relative_file and relative_file:match '^src/' then
          for _, item in ipairs(executables) do
            if item.kind == 'lib' then
              return item.path
            end
          end
        end
      end

      local choices = { 'Select a Cargo target:' }
      for i, item in ipairs(executables) do
        table.insert(choices, i .. '. ' .. item.name .. ' [' .. item.kind .. '] (' .. item.source .. ')')
      end
      local selection = vim.fn.inputlist(choices)
      if selection < 1 or selection > #executables then
        error('No Cargo target selected')
      end
      return executables[selection].path
    end

    dap.configurations.rust = {
      {
        name = 'Rust: Debug Cargo binary',
        type = 'codelldb',
        request = 'launch',
        program = function() return cargo_executable('build', 'bin') end,
        cwd = cargo_root,
        stopOnEntry = false,
      },
      {
        name = 'Rust: Debug Cargo test',
        type = 'codelldb',
        request = 'launch',
        program = function() return cargo_executable('test') end,
        cwd = cargo_root,
        stopOnEntry = false,
      },
    }

    -- Dap UI setup
    -- For more information, see |:help nvim-dap-ui|
    dapui.setup {
      layouts = {
        {
          elements = { 'scopes', 'breakpoints', 'stacks', 'watches' },
          position = 'left',
          size = 80,
        },
        {
          elements = { 'repl', 'console' },
          position = 'bottom',
          size = 10,
        },
      },
      -- Set icons to characters that are more likely to work in every terminal.
      --    Feel free to remove or use ones that you like more! :)
      --    Don't feel like these are good choices.
      icons = { expanded = '▾', collapsed = '▸', current_frame = '*' },
      controls = {
        icons = {
          pause = '⏸',
          play = '▶',
          step_into = '⏎',
          step_over = '⏭',
          step_out = '⏮',
          step_back = 'b',
          run_last = '▶▶',
          terminate = '⏹',
          disconnect = '⏏',
        },
      },
    }

    -- Change breakpoint icons
    -- vim.api.nvim_set_hl(0, 'DapBreak', { fg = '#e51400' })
    -- vim.api.nvim_set_hl(0, 'DapStop', { fg = '#ffcc00' })
    -- local breakpoint_icons = vim.g.have_nerd_font
    --     and { Breakpoint = '', BreakpointCondition = '', BreakpointRejected = '', LogPoint = '', Stopped = '' }
    --   or { Breakpoint = '●', BreakpointCondition = '⊜', BreakpointRejected = '⊘', LogPoint = '◆', Stopped = '⭔' }
    -- for type, icon in pairs(breakpoint_icons) do
    --   local tp = 'Dap' .. type
    --   local hl = (type == 'Stopped') and 'DapStop' or 'DapBreak'
    --   vim.fn.sign_define(tp, { text = icon, texthl = hl, numhl = hl })
    -- end

    dap.listeners.after.event_initialized['dapui_config'] = dapui.open
    dap.listeners.before.event_terminated['dapui_config'] = dapui.close
    dap.listeners.before.event_exited['dapui_config'] = dapui.close

    -- Install golang specific config
    require('dap-go').setup {
      delve = {
        -- On Windows delve must be run attached or it crashes.
        -- See https://github.com/leoluz/nvim-dap-go/blob/main/README.md#configuring
        detached = vim.fn.has 'win32' == 0,
      },
    }
  end,
}
