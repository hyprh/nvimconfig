local M = {}

local side_terminal

local function load_toggleterm()
  require('lazy').load({ plugins = { 'toggleterm.nvim' } })
  return require('toggleterm.terminal').Terminal
end

local function get_aerial_location_text()
  local aerial = package.loaded['aerial']
  if type(aerial) ~= 'table' or type(aerial.get_location) ~= 'function' then
    return nil
  end

  local ok_location, location = pcall(aerial.get_location, false)
  if not ok_location or type(location) ~= 'table' or vim.tbl_isempty(location) then
    return nil
  end

  local names = {}
  for _, symbol in ipairs(location) do
    if type(symbol) == 'table' and type(symbol.name) == 'string' and symbol.name ~= '' then
      table.insert(names, symbol.name)
    end
  end

  if vim.tbl_isempty(names) then
    return nil
  end

  return table.concat(names, ' > ')
end

local function patch_aerial_lsp_backend()
  local ok, backend = pcall(require, 'aerial.backends.lsp')
  if not ok or backend._nvim_compat_patched then
    return
  end

  local callbacks = require('aerial.backends.lsp.callbacks')
  local lsp_util = require('aerial.backends.lsp.util')

  backend.fetch_symbols = function(bufnr)
    if not bufnr or bufnr == 0 then
      bufnr = vim.api.nvim_get_current_buf()
    end

    local params = { textDocument = vim.lsp.util.make_text_document_params(bufnr) }
    local client = lsp_util.get_client(bufnr)
    if not client then
      return
    end

    local request_success = client.request('textDocument/documentSymbol', params, callbacks.symbol_callback, bufnr)
    if not request_success then
      vim.notify('Error requesting document symbols', vim.log.levels.WARN)
    end
  end

  backend.fetch_symbols_sync = function(bufnr, opts)
    if not bufnr or bufnr == 0 then
      bufnr = vim.api.nvim_get_current_buf()
    end

    opts = vim.tbl_extend('keep', opts or {}, {
      timeout = 4000,
    })

    local params = { textDocument = vim.lsp.util.make_text_document_params(bufnr) }
    local client = lsp_util.get_client(bufnr)
    if not client then
      vim.notify(string.format('No LSP client found that supports symbols in buffer %d', bufnr), vim.log.levels.WARN)
      return
    end

    local response
    local request_success = client.request(
      'textDocument/documentSymbol',
      params,
      function(err, result)
        response = { err = err, result = result }
      end,
      bufnr
    )

    if not request_success then
      vim.notify('Error requesting document symbols', vim.log.levels.WARN)
    end

    local wait_result = vim.wait(opts.timeout, function()
      return response ~= nil
    end, 10)

    if wait_result then
      if response.err then
        vim.notify(string.format('Error requesting document symbols: %s', response.err), vim.log.levels.WARN)
      else
        callbacks.handle_symbols(response.result, bufnr)
      end
    else
      vim.notify('Timeout when requesting document symbols', vim.log.levels.WARN)
    end
  end

  backend._nvim_compat_patched = true
end

function M.setup_colorscheme()
  vim.opt.termguicolors = true
  vim.cmd('colorscheme kanagawa')
end

function M.setup_nvim_tree_globals()
  vim.g.loaded_netrw = 1
  vim.g.loaded_netrwPlugin = 1
end

function M.setup_bufferline()
  require('bufferline').setup({
    options = {
      diagnostics = 'nvim_lsp',
      always_show_bufferline = true,
      offsets = {
        {
          filetype = 'NvimTree',
          text = 'File Explorer',
          text_align = 'left',
          separator = true,
        },
        {
          filetype = 'aerial',
          text = 'Symbols',
          text_align = 'left',
          separator = true,
        },
      },
    },
  })
end

function M.setup_lualine()
  local lualine_components = {
    'encoding',
    'fileformat',
    'filetype',
  }

  if package.loaded['aerial'] then
    table.insert(lualine_components, 1, {
      function()
        return get_aerial_location_text() or ''
      end,
      cond = function()
        return get_aerial_location_text() ~= nil
      end,
    })
  end

  require('lualine').setup({
    options = {
      theme = 'auto',
      globalstatus = true,
      component_separators = { left = '│', right = '│' },
      section_separators = { left = '', right = '' },
      disabled_filetypes = {
        statusline = { 'dashboard', 'alpha', 'starter' },
      },
    },
    sections = {
      lualine_a = { 'mode' },
      lualine_b = { 'branch', 'diff', 'diagnostics' },
      lualine_c = { { 'filename', path = 1 } },
      lualine_x = lualine_components,
      lualine_y = { 'progress' },
      lualine_z = { 'location' },
    },
  })
end

function M.setup_nvim_tree()
  local function nvim_tree_on_attach(bufnr)
    local api = require('nvim-tree.api')
    api.config.mappings.default_on_attach(bufnr)
  end

  require('nvim-tree').setup({
    sort = {
      sorter = 'case_sensitive',
    },
    view = {
      width = 32,
      preserve_window_proportions = true,
    },
    renderer = {
      group_empty = true,
      highlight_git = true,
      root_folder_label = false,
    },
    filters = {
      dotfiles = true,
    },
    update_focused_file = {
      enable = true,
      update_root = false,
    },
    diagnostics = {
      enable = true,
      show_on_dirs = true,
    },
    on_attach = nvim_tree_on_attach,
  })
end

function M.setup_toggleterm()
  require('toggleterm').setup({
    direction = 'float',
    float_opts = {
      border = 'single',
    },
    size = function(term)
      if term.direction == 'horizontal' then
        return 16
      end
      if term.direction == 'vertical' then
        return math.floor(vim.o.columns * 0.4)
      end
      return 20
    end,
  })
end

function M.toggle_side_terminal()
  local Terminal = load_toggleterm()

  if not side_terminal then
    side_terminal = Terminal:new({
      direction = 'vertical',
      hidden = true,
      close_on_exit = false,
      size = function()
        return math.max(40, math.floor(vim.o.columns / 3))
      end,
      on_open = function(term)
        vim.schedule(function()
          if term.window and vim.api.nvim_win_is_valid(term.window) then
            vim.api.nvim_set_current_win(term.window)
            vim.cmd('wincmd L')
            vim.api.nvim_win_set_width(term.window, math.max(40, math.floor(vim.o.columns / 3)))
            vim.cmd('startinsert')
          end
        end)
      end,
    })
  end

  side_terminal:toggle()
end

function M.setup_aerial()
  patch_aerial_lsp_backend()

  require('aerial').setup({
    backends = { 'lsp', 'treesitter', 'markdown', 'man' },
    layout = {
      default_direction = 'prefer_right',
      max_width = { 40, 0.3 },
      min_width = 24,
    },
    show_guides = true,
    highlight_on_hover = true,
    attach_mode = 'window',
    close_automatic_events = { 'unsupported' },
  })
end

function M.setup_indent_guides()
  require('ibl').setup({
    indent = {
      char = '▏',
    },
    scope = {
      enabled = true,
    },
  })
end

return M
