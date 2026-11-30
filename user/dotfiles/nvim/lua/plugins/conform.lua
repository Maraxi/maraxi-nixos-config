-- ##########################
-- ##      FORMATTING      ##
-- ##########################
require 'plugins.helpers'
do
  -- [[ Formatting ]]
  vim.pack.add { GH 'stevearc/conform.nvim' }
  local formatter_config = {
    go = { 'golangci-lint' },
    graphql = { 'prettier' },
    lua = { 'stylua' },
    nix = { 'nixfmt' },
    python = { 'ruff_fix', 'ruff_format' },
    sh = { 'shfmt', 'shellharden' },
    toml = {},
  }
  require('conform').setup {
    notify_on_error = true,
    format_on_save = function(bufnr)
      if formatter_config[vim.bo[bufnr].filetype] ~= nil then
        return { timeout_ms = 500 }
      else
        return nil
      end
    end,
    default_format_opts = {
      lsp_format = 'fallback', -- Use external formatters if configured below, otherwise use LSP formatting
    },
    -- You can also specify external formatters in here.
    formatters_by_ft = formatter_config,
    formatters = {
      shfmt = {
        append_args = { '--simplify', '--case-indent', '--indent=2' },
      },
    },
  }

  vim.keymap.set(
    { 'n', 'v' },
    '<leader>f',
    function() require('conform').format { async = true } end,
    { desc = '[F]ormat buffer' }
  )
end
