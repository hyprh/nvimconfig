local M = {}

local function find_git_root(path)
  if not path or path == '' then
    return nil
  end

  local git_dir = vim.fs.find('.git', {
    path = path,
    upward = true,
  })[1]

  if git_dir then
    return vim.fs.dirname(git_dir)
  end
end

local function current_repo_context(require_file)
  local bufname = vim.api.nvim_buf_get_name(0)
  local search_paths = {}

  if bufname ~= '' then
    local resolved = vim.uv.fs_realpath(bufname) or bufname
    table.insert(search_paths, vim.fn.fnamemodify(resolved, ':p:h'))
  end

  table.insert(search_paths, vim.uv.cwd())

  local seen = {}
  for _, path in ipairs(search_paths) do
    if path and path ~= '' and not seen[path] then
      seen[path] = true
      local root = find_git_root(path)
      if root then
        if require_file and bufname == '' then
          vim.notify('当前缓冲区没有关联文件，无法查看文件历史', vim.log.levels.WARN)
          return nil
        end
        return {
          root = root,
          bufname = bufname,
        }
      end
    end
  end

  vim.notify('当前文件和工作目录都不在 Git 仓库中，无法打开 Diffview', vim.log.levels.WARN)
  return nil
end

local function run_diffview_command(command, require_file)
  local ctx = current_repo_context(require_file)
  if not ctx then
    return
  end

  local args = {
    command,
    '-C' .. vim.fn.fnameescape(ctx.root),
  }

  if require_file then
    table.insert(args, '--')
    table.insert(args, vim.fn.fnameescape(ctx.bufname))
  end

  vim.cmd(table.concat(args, ' '))
end

function M.setup()
  require('gitsigns').setup({
    signs = {
      add = { text = '│' },
      change = { text = '│' },
      delete = { text = '_' },
      topdelete = { text = '‾' },
      changedelete = { text = '~' },
      untracked = { text = '┆' },
    },
    on_attach = function(bufnr)
      local gs = package.loaded.gitsigns

      local function map(mode, lhs, rhs, desc, extra)
        vim.keymap.set(mode, lhs, rhs, vim.tbl_extend('force', {
          buffer = bufnr,
          silent = true,
          noremap = true,
          desc = desc,
        }, extra or {}))
      end

      map('n', ']c', function()
        if vim.wo.diff then
          return ']c'
        end
        vim.schedule(gs.next_hunk)
        return '<Ignore>'
      end, 'Next hunk', { expr = true })

      map('n', '[c', function()
        if vim.wo.diff then
          return '[c'
        end
        vim.schedule(gs.prev_hunk)
        return '<Ignore>'
      end, 'Previous hunk', { expr = true })

      map('n', '<leader>hs', gs.stage_hunk, 'Stage hunk')
      map('n', '<leader>hr', gs.reset_hunk, 'Reset hunk')
      map('v', '<leader>hs', function()
        gs.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') })
      end, 'Stage selected hunk')
      map('v', '<leader>hr', function()
        gs.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') })
      end, 'Reset selected hunk')
      map('n', '<leader>hS', gs.stage_buffer, 'Stage buffer')
      map('n', '<leader>hu', gs.undo_stage_hunk, 'Undo stage hunk')
      map('n', '<leader>hR', gs.reset_buffer, 'Reset buffer')
      map('n', '<leader>hp', gs.preview_hunk, 'Preview hunk')
      map('n', '<leader>hb', function()
        gs.blame_line({ full = true })
      end, 'Blame line')
      map('n', '<leader>tb', gs.toggle_current_line_blame, 'Toggle line blame')
      map('n', '<leader>hd', gs.diffthis, 'Diff this')
      map('n', '<leader>hD', function()
        gs.diffthis('~')
      end, 'Diff against previous revision')
      map('n', '<leader>td', gs.toggle_deleted, 'Toggle deleted lines')
      map({ 'o', 'x' }, 'ih', ':<C-U>Gitsigns select_hunk<CR>', 'Select hunk')
    end,
  })
end

function M.setup_diffview()
  require('diffview').setup({
    enhanced_diff_hl = true,
    use_icons = true,
    file_panel = {
      listing_style = 'tree',
      win_config = {
        position = 'left',
        width = 36,
      },
    },
    view = {
      default = {
        layout = 'diff2_horizontal',
      },
      file_history = {
        layout = 'diff2_horizontal',
      },
    },
  })
end

function M.open_diffview()
  run_diffview_command('DiffviewOpen', false)
end

function M.file_history_current()
  run_diffview_command('DiffviewFileHistory', true)
end

function M.file_history_repo()
  run_diffview_command('DiffviewFileHistory', false)
end

return M
