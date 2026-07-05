local treesitter = require('config.treesitter')

local function patch_copilot_lsp_request(copilot)
  if type(copilot) ~= 'table' or copilot._nvim_config_lsp_request_patched then
    return copilot
  end

  copilot.lsp_request = function(client_id, method, params, bufnr)
    local client = vim.lsp.get_client_by_id(client_id)
    if not client then
      return
    end
    if bufnr == vim.NIL then
      bufnr = nil
    end
    local id
    local handler = function(err, result)
      vim.call('copilot#client#LspResponse', client_id, { id = id, error = err, result = result })
    end
    _, id = client.request(method, params, handler, bufnr)
    return id
  end

  copilot._nvim_config_lsp_request_patched = true
  return copilot
end

local function preload_patched_copilot()
  if package.loaded._copilot then
    patch_copilot_lsp_request(package.loaded._copilot)
    return
  end

  package.preload._copilot = function()
    local path = vim.fn.stdpath('data') .. '/lazy/copilot.vim/lua/_copilot.lua'
    return patch_copilot_lsp_request(dofile(path))
  end
end

local function call_copilot_function(name)
  if vim.fn.exists('*' .. name) == 1 then
    pcall(vim.fn[name])
  end
end

local function wake_copilot()
  call_copilot_function('copilot#Init')
  call_copilot_function('copilot#OnFileType')
  call_copilot_function('copilot#OnBufEnter')

  if vim.fn.mode():match('^[iR]') then
    call_copilot_function('copilot#OnInsertEnter')
  end
end

return {
  {
    'numToStr/Comment.nvim',
    event = 'VeryLazy',
    config = function()
      require('Comment').setup({
        toggler = {
          line = '<leader>/',
        },
        opleader = {
          line = '<leader>/',
        },
      })
    end,
  },
  {
    'johnseth97/codex.nvim',
    cmd = { 'Codex', 'CodexToggle' },
    keys = {
      {
        '<leader>cc',
        function()
          require('codex').toggle()
        end,
        desc = 'Toggle Codex',
        mode = { 'n', 't' },
      },
    },
    opts = {
      autoinstall = true,
      -- open Codex in a right-hand vertical split instead of a floating window
      panel = true,
    },
  },
  {
    'github/copilot.vim',
    cmd = 'Copilot',
    event = 'InsertEnter',
    init = function()
      vim.g.copilot_no_tab_map = true
      vim.g.copilot_hide_during_completion = false
      vim.g.copilot_idle_delay = 100
      preload_patched_copilot()
    end,
    config = function()
      local ok, copilot = pcall(require, '_copilot')
      if ok then
        patch_copilot_lsp_request(copilot)
      end

      vim.schedule(wake_copilot)
      vim.defer_fn(wake_copilot, 200)

      vim.keymap.set('i', '<M-l>', 'copilot#Accept("\\<CR>")', {
        expr = true,
        replace_keycodes = false,
        silent = true,
        desc = 'Accept Copilot suggestion',
      })
      vim.keymap.set('i', '<C-l>', 'copilot#Accept("\\<CR>")', {
        expr = true,
        replace_keycodes = false,
        silent = true,
        desc = 'Accept Copilot suggestion',
      })
      vim.keymap.set('i', '<F3>', 'copilot#Accept("\\<CR>")', {
        expr = true,
        replace_keycodes = false,
        silent = true,
        desc = 'Accept Copilot suggestion',
      })
      vim.keymap.set('i', '<M-]>', '<Plug>(copilot-next)', { silent = true, desc = 'Next Copilot suggestion' })
      vim.keymap.set('i', '<M-[>', '<Plug>(copilot-previous)', { silent = true, desc = 'Previous Copilot suggestion' })
      vim.keymap.set('i', '<C-]>', '<Plug>(copilot-dismiss)', { silent = true, desc = 'Dismiss Copilot suggestion' })
      vim.keymap.set('i', '<C-g>', '<Plug>(copilot-suggest)', { silent = true, desc = 'Trigger Copilot suggestion' })
      vim.keymap.set('i', '<F2>', function()
        vim.fn['copilot#Suggest']()
      end, { silent = true, desc = 'Trigger Copilot suggestion' })
    end,
  },
  {
    'coder/claudecode.nvim',
    -- default keymaps use <leader>a* which clashes with our LSP code-action maps,
    -- so we bind our own under <leader>c* (parallel to Codex's <leader>cc).
    cmd = {
      'ClaudeCode',
      'ClaudeCodeFocus',
      'ClaudeCodeSelectModel',
      'ClaudeCodeAdd',
      'ClaudeCodeSend',
      'ClaudeCodeDiffAccept',
      'ClaudeCodeDiffDeny',
    },
    keys = {
      { '<leader>cl', '<cmd>ClaudeCode<cr>', desc = 'Toggle Claude Code', mode = { 'n', 't' } },
      { '<leader>cs', '<cmd>ClaudeCodeSend<cr>', desc = 'Send selection to Claude', mode = 'x' },
      { '<leader>ca', '<cmd>ClaudeCodeDiffAccept<cr>', desc = 'Accept Claude diff' },
      { '<leader>cx', '<cmd>ClaudeCodeDiffDeny<cr>', desc = 'Deny Claude diff' },
    },
    opts = {
      terminal = {
        split_side = 'right',
        split_width_percentage = 0.30,
        -- use Neovim's built-in terminal so we don't need folke/snacks.nvim
        provider = 'native',
      },
    },
  },
  {
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate',
    config = treesitter.setup,
  },
}
