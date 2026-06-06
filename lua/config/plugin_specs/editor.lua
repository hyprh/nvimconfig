local treesitter = require('config.treesitter')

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
    end,
    config = function()
      local ok, copilot = pcall(require, '_copilot')
      if ok then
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
      end

      vim.keymap.set('i', '<M-l>', 'copilot#Accept("\\<CR>")', {
        expr = true,
        replace_keycodes = false,
        silent = true,
        desc = 'Accept Copilot suggestion',
      })
      vim.keymap.set('i', '<M-]>', '<Plug>(copilot-next)', { silent = true, desc = 'Next Copilot suggestion' })
      vim.keymap.set('i', '<M-[>', '<Plug>(copilot-previous)', { silent = true, desc = 'Previous Copilot suggestion' })
      vim.keymap.set('i', '<C-]>', '<Plug>(copilot-dismiss)', { silent = true, desc = 'Dismiss Copilot suggestion' })
    end,
  },
  {
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate',
    config = treesitter.setup,
  },
}
