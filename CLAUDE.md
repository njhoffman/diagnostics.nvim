# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

diagnostics.nvim is a Neovim plugin that wraps `vim.diagnostic` with scope-based handler dispatching. It creates user commands (`DiagCursor`, `DiagLine`, `DiagBuffer`, `DiagWorkspace`, `DiagNext`, `DiagPrev`) that route to registered handlers based on scope.

## Architecture

- `lua/diagnostics/init.lua` - Plugin entry point. `setup(opts)` initializes handler factories, stores instances internally, and creates user commands with scope-aware tab completion.
- `lua/diagnostics/config.lua` - Defaults, module-level state (`handlers`, `scopes`, `active_handlers`), and helper functions: `resolve_handler`, `handlers_for_scope`, `parse_severity`, `deactivate_handler`/`activate_handler`.
- `lua/diagnostics/commands.lua` - Scope functions that retrieve diagnostics at different granularities via `vim.diagnostic.get()`. Also provides `diagJump` for next/prev navigation.

### Handler contract

Each handler is a factory function returning a table with:
- `scopes` - table of `{cursor=bool, line=bool, buffer=bool, workspace=bool}` indicating supported scopes
- `show(opts)` - display diagnostics, receives `{scope, severity, diagnostics}`
- `hide()` - (optional) deactivate/clean up display state; called automatically when switching handlers

Handler instances are stored internally in `config.handlers`, not on `vim.diagnostic.handlers`.

### Command dispatch

Scope commands accept `[handler_name] [severity]` args. If the first arg matches a severity name, it's treated as severity with no handler override. The dispatch: deactivates the previous handler for that scope, fetches diagnostics, filters by severity, calls `handler.show(opts)`, then tracks the new active handler.

## Development Commands

- `make test` - run plenary tests
- `make lint` - run luacheck + stylua check
- `make format` - format with stylua
- `make luacheck` / `make stylua` - run individually
