-- Main plugin tests
local assert = require("luassert")
local python_inspector = require("python-inspector")

describe("Python Inspector Main Plugin", function()
    before_each(function()
        -- Reset plugin state
        python_inspector = require("python-inspector")
    end)

    describe("setup", function()
        it("should initialize with default config", function()
            python_inspector.setup()
            assert.is_not_nil(python_inspector.config)
            assert.equals(true, python_inspector.config.auto_refresh)
            assert.equals(1000, python_inspector.config.refresh_delay)
        end)

        it("should merge custom config", function()
            python_inspector.setup({
                auto_refresh = false,
                refresh_delay = 2000,
                custom_option = "test",
            })
            assert.equals(false, python_inspector.config.auto_refresh)
            assert.equals(2000, python_inspector.config.refresh_delay)
            assert.equals("test", python_inspector.config.custom_option)
        end)
    end)

    describe("commands", function()
        before_each(function()
            python_inspector.setup()
        end)

        it("should create user commands", function()
            -- Check if commands are created
            local commands = vim.api.nvim_get_commands({})
            assert.is_not_nil(commands.PyInspectorToggle)
            assert.is_not_nil(commands.PyInspectorRefresh)
            assert.is_not_nil(commands.PyInspectorExecute)
        end)
    end)

    describe("python execution", function()
        it("should handle empty code", function()
            local result = python_inspector.execute_python("")
            -- Should not crash or error
            assert.is_not_nil(result)
        end)

        it("should validate python syntax", function()
            local utils = require("python-inspector.utils")
            assert.is_true(utils.is_valid_python_syntax("print('hello')"))
            assert.is_false(utils.is_valid_python_syntax("print('hello'"))
            assert.is_false(utils.is_valid_python_syntax(""))
        end)
    end)
end)
