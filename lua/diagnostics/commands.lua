local M = {}

M.diagCursor = function()
  local cursor = vim.api.nvim_win_get_cursor(0)
  local bufnr = vim.api.nvim_get_current_buf()
  local diag = vim.diagnostic.get(bufnr, { lnum = cursor[1] - 1 })
  local col = cursor[2]
  return vim.tbl_filter(function(d)
    return col >= d.col and col <= (d.end_col or d.col)
  end, diag)
end

M.diagLine = function()
  local cursor = vim.api.nvim_win_get_cursor(0)
  local bufnr = vim.api.nvim_get_current_buf()
  return vim.diagnostic.get(bufnr, { lnum = cursor[1] - 1 })
end

M.diagBuffer = function()
  local bufnr = vim.api.nvim_get_current_buf()
  return vim.diagnostic.get(bufnr)
end

M.diagWorkspace = function()
  return vim.diagnostic.get()
end

M.diagJump = function(direction, count, severity)
  local jump_fn = direction == "next" and vim.diagnostic.goto_next or vim.diagnostic.goto_prev
  local opts = {}
  if severity then
    opts.severity = { min = severity }
  end
  for _ = 1, (count or 1) do
    jump_fn(opts)
  end
end

return M
