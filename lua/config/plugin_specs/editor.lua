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
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate',
    config = treesitter.setup,
  },
}
