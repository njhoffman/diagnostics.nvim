local M = {}

M.defaults = {
  scopes = {
    cursor = "default",
    line = "default",
    buffer = "quickfix",
    workspace = "quickfix",
  },
  handlers = {},
}

-- Populated by setup()
M.handlers = {}
M.scopes = {}
M.active_handlers = {}

M.severity_map = {
  ERROR = vim.diagnostic.severity.ERROR,
  WARN = vim.diagnostic.severity.WARN,
  INFO = vim.diagnostic.severity.INFO,
  HINT = vim.diagnostic.severity.HINT,
}

M.parse_severity = function(str)
  if not str then
    return nil
  end
  return M.severity_map[string.upper(str)]
end

M.resolve_handler = function(scope, handler_name)
  handler_name = handler_name or M.scopes[scope]
  if not handler_name then
    vim.notify(
      "diagnostics.nvim: no default handler for scope '" .. scope .. "'",
      vim.log.levels.WARN
    )
    return nil
  end
  local handler = M.handlers[handler_name]
  if not handler then
    vim.notify("diagnostics.nvim: handler '" .. handler_name .. "' not found", vim.log.levels.WARN)
    return nil
  end
  if handler.scopes and not handler.scopes[scope] then
    vim.notify(
      "diagnostics.nvim: handler '" .. handler_name .. "' does not support scope '" .. scope .. "'",
      vim.log.levels.WARN
    )
    return nil
  end
  return handler
end

M.deactivate_handler = function(scope)
  local active_name = M.active_handlers[scope]
  if not active_name then
    return
  end
  local handler = M.handlers[active_name]
  if handler and handler.hide then
    handler.hide()
  end
  M.active_handlers[scope] = nil
end

M.activate_handler = function(scope, handler_name)
  M.active_handlers[scope] = handler_name
end

M.handlers_for_scope = function(scope)
  local names = {}
  for name, handler in pairs(M.handlers) do
    if handler.scopes and handler.scopes[scope] then
      table.insert(names, name)
    end
  end
  table.sort(names)
  return names
end

return M
