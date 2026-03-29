describe("diagnostics.init", function()
  local diagnostics
  local config

  local show_calls = {}
  local hide_calls = {}

  local mock_float_handler = function()
    return {
      scopes = { cursor = true, line = true, buffer = false, workspace = false },
      show = function(opts)
        table.insert(show_calls, { handler = "default", opts = opts })
      end,
      hide = function()
        table.insert(hide_calls, { handler = "default" })
      end,
    }
  end

  local mock_quickfix_handler = function()
    return {
      scopes = { cursor = false, line = false, buffer = true, workspace = true },
      show = function(opts)
        table.insert(show_calls, { handler = "quickfix", opts = opts })
      end,
      hide = function()
        table.insert(hide_calls, { handler = "quickfix" })
      end,
    }
  end

  local mock_no_hide_handler = function()
    return {
      scopes = { cursor = true, line = true, buffer = false, workspace = false },
      show = function(opts)
        table.insert(show_calls, { handler = "nohide", opts = opts })
      end,
    }
  end

  local mock_config = {
    handlers = {
      default = mock_float_handler,
      quickfix = mock_quickfix_handler,
    },
    scopes = {
      cursor = "default",
      line = "default",
      buffer = "quickfix",
      workspace = "quickfix",
    },
  }

  before_each(function()
    show_calls = {}
    hide_calls = {}
    package.loaded["diagnostics"] = nil
    package.loaded["diagnostics.init"] = nil
    package.loaded["diagnostics.config"] = nil
    package.loaded["diagnostics.commands"] = nil
    diagnostics = require("diagnostics")
    config = require("diagnostics.config")

    -- Clean up commands from previous runs
    for _, name in ipairs({ "DiagCursor", "DiagLine", "DiagBuffer", "DiagWorkspace", "DiagNext", "DiagPrev" }) do
      pcall(vim.api.nvim_del_user_command, name)
    end
  end)

  describe("setup", function()
    it("initializes handlers from factories", function()
      diagnostics.setup(mock_config)
      assert.is_not_nil(config.handlers.default)
      assert.is_not_nil(config.handlers.quickfix)
      assert.is_function(config.handlers.default.show)
      assert.is_function(config.handlers.quickfix.show)
    end)

    it("stores scope mapping", function()
      diagnostics.setup(mock_config)
      assert.are.equal("default", config.scopes.cursor)
      assert.are.equal("quickfix", config.scopes.buffer)
    end)

    it("merges user scopes with defaults", function()
      diagnostics.setup({
        handlers = mock_config.handlers,
        scopes = { cursor = "quickfix" },
      })
      assert.are.equal("quickfix", config.scopes.cursor)
      assert.are.equal("default", config.scopes.line)
    end)

    it("creates scope commands", function()
      diagnostics.setup(mock_config)
      local commands = vim.api.nvim_get_commands({})
      assert.is_not_nil(commands.DiagCursor)
      assert.is_not_nil(commands.DiagLine)
      assert.is_not_nil(commands.DiagBuffer)
      assert.is_not_nil(commands.DiagWorkspace)
    end)

    it("creates jump commands", function()
      diagnostics.setup(mock_config)
      local commands = vim.api.nvim_get_commands({})
      assert.is_not_nil(commands.DiagNext)
      assert.is_not_nil(commands.DiagPrev)
    end)
  end)

  describe("scope command dispatch", function()
    before_each(function()
      diagnostics.setup(mock_config)
    end)

    it("calls default handler show for DiagCursor", function()
      vim.cmd("DiagCursor")
      assert.are.equal(1, #show_calls)
      assert.are.equal("default", show_calls[1].handler)
      assert.are.equal("cursor", show_calls[1].opts.scope)
    end)

    it("calls quickfix handler show for DiagBuffer", function()
      vim.cmd("DiagBuffer")
      assert.are.equal(1, #show_calls)
      assert.are.equal("quickfix", show_calls[1].handler)
      assert.are.equal("buffer", show_calls[1].opts.scope)
    end)

    it("passes severity when provided", function()
      vim.cmd("DiagBuffer ERROR")
      assert.are.equal(1, #show_calls)
      assert.are.equal(vim.diagnostic.severity.ERROR, show_calls[1].opts.severity)
    end)

    it("allows handler override", function()
      -- quickfix supports buffer scope but default does not
      -- This should warn and not call show
      vim.cmd("DiagBuffer default")
      assert.are.equal(0, #show_calls)
    end)
  end)

  describe("hide/activate lifecycle", function()
    before_each(function()
      diagnostics.setup(mock_config)
    end)

    it("tracks active handler after show", function()
      vim.cmd("DiagCursor")
      assert.are.equal("default", config.active_handlers.cursor)
    end)

    it("calls hide on previous handler when switching", function()
      vim.cmd("DiagBuffer")
      assert.are.equal(0, #hide_calls)
      assert.are.equal("quickfix", config.active_handlers.buffer)

      -- Call again - should hide the previous quickfix handler
      vim.cmd("DiagBuffer")
      assert.are.equal(1, #hide_calls)
      assert.are.equal("quickfix", hide_calls[1].handler)
    end)

    it("does not error when handler has no hide method", function()
      diagnostics.setup({
        handlers = {
          default = mock_float_handler,
          nohide = mock_no_hide_handler,
          quickfix = mock_quickfix_handler,
        },
        scopes = { cursor = "nohide", line = "default", buffer = "quickfix", workspace = "quickfix" },
      })
      -- Activate nohide handler
      vim.cmd("DiagCursor")
      assert.are.equal("nohide", config.active_handlers.cursor)
      -- Switch to default - should not error even though nohide has no hide()
      vim.cmd("DiagCursor default")
      assert.are.equal(0, #hide_calls)
      assert.are.equal("default", config.active_handlers.cursor)
    end)

    it("clears active handler on deactivate", function()
      vim.cmd("DiagCursor")
      assert.are.equal("default", config.active_handlers.cursor)
      config.deactivate_handler("cursor")
      assert.is_nil(config.active_handlers.cursor)
      assert.are.equal(1, #hide_calls)
    end)
  end)
end)
