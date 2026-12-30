# lint's commands are always printed, so its output says what ran (test-progress names each step by it)
ifndef VERBOSE
.SILENT: test format
endif

test:
	@echo "Running diagnostics.nvim tests..."
	nvim --headless --noplugin -u tests/minimal_init.lua \
		-c "PlenaryBustedDirectory tests/unit/ { minimal_init = 'tests/minimal_init.lua' }"

luacheck:
	luacheck lua/

stylua:
	stylua --check lua/ && echo 'stylua: every file formatted'

lint: luacheck stylua

format:
	stylua lua/

.PHONY: test luacheck stylua lint format
