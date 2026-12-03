local function open_remote(kind)
  local file = vim.api.nvim_buf_get_name(0)
  local dir = vim.fn.isdirectory(file) == 1 and file or vim.fs.dirname(file)
  local function git(...)
    local r = vim.system({ 'git', '-C', dir, ... }, { text = true }):wait()
    return r.code == 0 and vim.trim(r.stdout) or nil
  end

  local root, remote = git('rev-parse', '--show-toplevel'), git('remote', 'get-url', 'origin')
  if not (root and remote) then return vim.notify('Not in a git repo with an origin remote', vim.log.levels.WARN) end

  -- git@host:org/repo.git, ssh://git@host/org/repo.git, https://host/org/repo.git -> https://host/org/repo
  local url = remote:gsub('^ssh://', ''):gsub('^https?://', ''):gsub('^[^@/]+@', ''):gsub(':', '/', 1):gsub('%.git$', '')
  url = 'https://' .. url

  local ref = git('rev-parse', '--abbrev-ref', 'HEAD')
  if not ref or ref == 'HEAD' then ref = git('rev-parse', 'HEAD') end -- detached HEAD

  local rel = vim.fs.normalize(file):sub(#root + 2)
  if kind == 'tree' then
    -- file browser: the directory containing the current file
    local d = vim.fs.dirname(rel)
    url = ('%s/tree/%s%s'):format(url, ref, (d == '.' or d == '') and '' or '/' .. d)
  else
    url = ('%s/blob/%s/%s#L%d'):format(url, ref, rel, vim.fn.line '.')
  end
  vim.ui.open(url)
end

vim.keymap.set('n', '<leader>gb', function() open_remote 'tree' end, { desc = '[G]it remote [B]rowse directory' })
vim.keymap.set('n', '<leader>gf', function() open_remote 'blob' end, { desc = '[G]it remote open [F]ile at line' })
