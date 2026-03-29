describe("diagnostics.config", function()
  local config

  before_each(function()
    package.loaded["diagnostics.config"] = nil
    config = require("diagnostics.config")
    config.handlers = {}
    config.scopes = {}
  end)

  describe("parse_severity", function()
    it("maps valid severity strings", function()
      assert.are.equal(vim.diagnostic.severity.ERROR, config.parse_severity("ERROR"))
      assert.are.equal(vim.diagnostic.severity.WARN, config.parse_severity("WARN"))
      assert.are.equal(vim.diagnostic.severity.INFO, config.parse_severity("INFO"))
      assert.are.equal(vim.diagnostic.severity.HINT, config.parse_severity("HINT"))
    end)

    it("is case insensitive", function()
      assert.are.equal(vim.diagnostic.severity.ERROR, config.parse_severity("error"))
      assert.are.equal(vim.diagnostic.severity.WARN, config.parse_severity("warn"))
    end)

    it("returns nil for nil input", function()
      assert.is_nil(config.parse_severity(nil))
    end)

    it("returns nil for invalid strings", function()
      assert.is_nil(config.parse_severity("INVALID"))
      assert.is_nil(config.parse_severity(""))
    end)
  end)

  describe("resolve_handler", function()
    local mock_handler = {
      scopes = { cursor = true, line = true, buffer = false, workspace = false },
      show = function() end,
    }

    before_each(function()
      config.handlers = { default = mock_handler }
      config.scopes = { cursor = "default", line = "default" }
    end)

    it("resolves default handler for scope", function()
      local handler = config.resolve_handler("cursor")
      assert.are.equal(mock_handler, handler)
    end)

    it("resolves explicit handler by name", function()
      local handler = config.resolve_handler("cursor", "default")
      assert.are.equal(mock_handler, handler)
    end)

    it("returns nil and warns when no default for scope", function()
      local handler = config.resolve_handler("workspace")
      assert.is_nil(handler)
    end)

    it("returns nil and warns when handler not found", function()
      local handler = config.resolve_handler("cursor", "nonexistent")
      assert.is_nil(handler)
    end)

    it("returns nil and warns when handler does not support scope", function()
      config.scopes.buffer = "default"
      local handler = config.resolve_handler("buffer")
      assert.is_nil(handler)
    end)
  end)

  describe("handlers_for_scope", function()
    before_each(function()
      config.handlers = {
        default = { scopes = { cursor = true, line = true, buffer = false, workspace = false } },
        lines = { scopes = { cursor = true, line = true, buffer = false, workspace = false } },
        quickfix = { scopes = { cursor = false, line = false, buffer = true, workspace = true } },
      }
    end)

    it("returns handlers supporting cursor scope", function()
      local names = config.handlers_for_scope("cursor")
      assert.are.same({ "default", "lines" }, names)
    end)

    it("returns handlers supporting buffer scope", function()
      local names = config.handlers_for_scope("buffer")
      assert.are.same({ "quickfix" }, names)
    end)

    it("returns empty table when no handlers match", function()
      local names = config.handlers_for_scope("nonexistent")
      assert.are.same({}, names)
    end)

    it("returns sorted results", function()
      local names = config.handlers_for_scope("line")
      assert.are.equal(names[1], "default")
      assert.are.equal(names[2], "lines")
    end)
  end)
end)
