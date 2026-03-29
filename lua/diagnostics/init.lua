local config = require("diagnostics.config")
local commands = require("diagnostics.commands")

local scope_commands = {
  DiagCursor = { scope = "cursor", fetch = commands.diagCursor },
  DiagLine = { scope = "line", fetch = commands.diagLine },
  DiagBuffer = { scope = "buffer", fetch = commands.diagBuffer },
  DiagWorkspace = { scope = "workspace", fetch = commands.diagWorkspace },
}

local jump_commands = {
  DiagNext = { direction = "next" },
  DiagPrev = { direction = "prev" },
}

local filter_by_severity = function(diagnostics, severity)
  if not severity then
    return diagnostics
  end
  return vim.tbl_filter(function(d)
    return d.severity <= severity
  end, diagnostics)
end

local scope_command_handler = function(cmd_def)
  return function(ev)
    local handler_name = ev.fargs[1]
    local severity_str = ev.fargs[2]

    -- If first arg looks like a severity, treat it as severity with no handler override
    if handler_name and config.severity_map[string.upper(handler_name)] then
      severity_str = handler_name
      handler_name = nil
    end

    local severity = config.parse_severity(severity_str)
    local handler = config.resolve_handler(cmd_def.scope, handler_name)
    if not handler then
      return
    end

    config.deactivate_handler(cmd_def.scope)

    local diagnostics = cmd_def.fetch()
    diagnostics = filter_by_severity(diagnostics, severity)

    handler.show({
      scope = cmd_def.scope,
      severity = severity,
      diagnostics = diagnostics,
    })

    config.activate_handler(cmd_def.scope, handler_name or config.scopes[cmd_def.scope])
  end
end

local jump_command_handler = function(cmd_def)
  return function(ev)
    local severity_str = ev.fargs[1]
    local count = tonumber(ev.fargs[2]) or 1
    local severity = config.parse_severity(severity_str)
    commands.diagJump(cmd_def.direction, count, severity)
  end
end

local M = {}

M.setup = function(opts)
  opts = opts or {}

  config.handlers = {}
  config.active_handlers = {}
  for name, factory in pairs(opts.handlers or {}) do
    config.handlers[name] = factory()
  end

  config.scopes = vim.tbl_deep_extend("force", config.defaults.scopes, opts.scopes or {})

  for cmd_name, cmd_def in pairs(scope_commands) do
    vim.api.nvim_create_user_command(cmd_name, scope_command_handler(cmd_def), {
      nargs = "*",
      complete = function(_, cmdline, _)
        local args = vim.split(vim.trim(cmdline), "%s+")
        if #args <= 2 then
          local completions = config.handlers_for_scope(cmd_def.scope)
          vim.list_extend(completions, vim.tbl_keys(config.severity_map))
          return completions
        elseif #args == 3 then
          return vim.tbl_keys(config.severity_map)
        end
        return {}
      end,
    })
  end

  for cmd_name, cmd_def in pairs(jump_commands) do
    vim.api.nvim_create_user_command(cmd_name, jump_command_handler(cmd_def), {
      nargs = "*",
      complete = function(_, cmdline, _)
        local args = vim.split(vim.trim(cmdline), "%s+")
        if #args <= 2 then
          return vim.tbl_keys(config.severity_map)
        end
        return {}
      end,
    })
  end
end

return M
