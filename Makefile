ifndef VERBOSE
.SILENT:
endif

test:
	@echo "Running diagnostics.nvim tests..."
	nvim --headless --noplugin -u tests/minimal_init.lua \
		-c "PlenaryBustedDirectory tests/unit/ { minimal_init = 'tests/minimal_init.lua' }"

luacheck:
	luacheck lua/

stylua:
	stylua --check lua/

lint: luacheck stylua

format:
	stylua lua/

.PHONY: test luacheck stylua lint format
