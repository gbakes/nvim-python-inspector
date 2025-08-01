-- Object viewer UI tests
local assert = require("luassert")
local object_viewer = require("python-inspector.object_viewer")

describe("Object Viewer", function()
    before_each(function()
        -- Close any existing windows
        object_viewer.close()
    end)

    after_each(function()
        object_viewer.close()
    end)

    describe("window management", function()
        it("should create window", function()
            object_viewer.create_window()
            assert.is_not_nil(object_viewer.win)
            assert.is_not_nil(object_viewer.buf)
            assert.is_true(vim.api.nvim_win_is_valid(object_viewer.win))
            assert.is_true(vim.api.nvim_buf_is_valid(object_viewer.buf))
        end)

        it("should close window", function()
            object_viewer.create_window()
            local win = object_viewer.win
            object_viewer.close()
            assert.is_false(vim.api.nvim_win_is_valid(win))
        end)

        it("should toggle window", function()
            -- Initially closed
            assert.is_nil(object_viewer.win)

            -- Toggle open
            object_viewer.toggle()
            assert.is_not_nil(object_viewer.win)
            assert.is_true(vim.api.nvim_win_is_valid(object_viewer.win))

            -- Toggle closed
            object_viewer.toggle()
            assert.is_false(vim.api.nvim_win_is_valid(object_viewer.win))
        end)
    end)

    describe("variable display", function()
        it("should update display with variables", function()
            object_viewer.create_window()

            local test_variables = {
                test_var = {
                    type = "int",
                    repr = "42",
                    value = 42,
                },
                test_df = {
                    type = "DataFrame",
                    shape = { 3, 2 },
                    columns = { "A", "B" },
                    repr = "DataFrame with 3 rows, 2 columns",
                },
            }

            object_viewer.update_display(test_variables)

            -- Check that buffer was updated
            local lines = vim.api.nvim_buf_get_lines(object_viewer.buf, 0, -1, false)
            assert.is_true(#lines > 0)

            -- Check for variable names in output
            local content = table.concat(lines, "\n")
            assert.is_true(string.find(content, "test_var") ~= nil)
            assert.is_true(string.find(content, "test_df") ~= nil)
        end)

        it("should handle empty variables", function()
            object_viewer.create_window()
            object_viewer.update_display({})

            local lines = vim.api.nvim_buf_get_lines(object_viewer.buf, 0, -1, false)
            local content = table.concat(lines, "\n")
            assert.is_true(string.find(content, "No variables") ~= nil)
        end)
    end)

    describe("variable inspection", function()
        it("should get current variable name", function()
            object_viewer.create_window()

            -- Set up test content
            local test_lines = {
                "┌─ Python Variables ─┐",
                "",
                "📦 test_var [int]",
                "   💭 42",
            }

            vim.api.nvim_buf_set_lines(object_viewer.buf, 0, -1, false, test_lines)
            vim.api.nvim_win_set_cursor(object_viewer.win, { 3, 0 })

            local var_name = object_viewer.get_current_variable()
            assert.equals("test_var", var_name)
        end)
    end)
end)
