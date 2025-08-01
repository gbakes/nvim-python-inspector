-- Manual test runner for nvim-python-inspector
-- Usage: :source scripts/test_manual.lua

local python_inspector = require("python-inspector")

-- Setup with test configuration
python_inspector.setup({
    auto_refresh = false, -- Disable for testing
    refresh_delay = 500,
    python_path = "python3",
})

print("🧪 Python Inspector loaded for manual testing")
print("")
print("📋 Available Commands:")
print("  :PyInspectorToggle          - Toggle variable browser")
print("  :PyInspectorRefresh         - Refresh variables")
print("  :PyInspectorExecute <code>  - Execute Python code")
print("  :PyInspectorExecuteSelection - Execute selected code")
print("")
print("🔧 Lua Functions:")
print("  require('python-inspector').execute_python('x = 42')")
print("  require('python-inspector').toggle_object_viewer()")
print("  require('python-inspector').refresh_variables()")
print("")
print("⌨️  Default Keymaps:")
print("  <leader>pi  - Toggle inspector")
print("  <leader>pe  - Execute line/selection")
print("  <leader>pr  - Refresh variables")
print("")
print("🐍 Test Python Code:")
print("  x = 42")
print("  import pandas as pd")
print("  df = pd.DataFrame({'A': [1, 2, 3], 'B': [4, 5, 6]})")
print("  import numpy as np")
print("  arr = np.array([1, 2, 3, 4, 5])")
print("")
print("✅ Ready for testing! Try :PyInspectorToggle")

-- Setup some test keymaps that don't conflict
vim.keymap.set("n", "<F9>", python_inspector.toggle_object_viewer, { desc = "Toggle Python Inspector (Test)" })

vim.keymap.set("v", "<F10>", python_inspector.execute_selection, { desc = "Execute Python Selection (Test)" })

vim.keymap.set("n", "<F11>", python_inspector.refresh_variables, { desc = "Refresh Python Variables (Test)" })

-- Test the Python bridge directly
local function test_python_bridge()
    local bridge = require("python-inspector.python_bridge")

    print("🔗 Testing Python bridge...")

    -- Test backend startup
    local success = bridge.start_python_backend()
    if success then
        print("✅ Python backend started successfully")
    else
        print("❌ Failed to start Python backend")
        return false
    end

    -- Test simple execution
    bridge.execute_python('test_var = "Hello from manual test"', function(result, error)
        if error then
            print("❌ Execution failed: " .. error)
        else
            print("✅ Code executed successfully")
        end
    end)

    -- Test variable retrieval
    bridge.get_variables(function(variables)
        if variables then
            print("✅ Variables retrieved:")
            for name, info in pairs(variables) do
                print(string.format("  - %s [%s]: %s", name, info.type, info.repr or ""))
            end
        else
            print("❌ Failed to get variables")
        end
    end)

    return true
end

-- Test the object viewer
local function test_object_viewer()
    local viewer = require("python-inspector.object_viewer")

    print("🖼️  Testing object viewer...")

    -- Test window creation
    viewer.create_window()
    if viewer.win and vim.api.nvim_win_is_valid(viewer.win) then
        print("✅ Object viewer window created")

        -- Test with sample variables
        local test_variables = {
            test_int = {
                type = "int",
                repr = "42",
                value = 42,
            },
            test_string = {
                type = "str",
                repr = "'Hello World'",
                length = 11,
            },
            test_list = {
                type = "list",
                repr = "[1, 2, 3, 4, 5]",
                length = 5,
                elements = { 1, 2, 3, 4, 5 },
            },
        }

        viewer.update_display(test_variables)
        print("✅ Object viewer updated with test data")

        return true
    else
        print("❌ Failed to create object viewer window")
        return false
    end
end

-- Create test commands
vim.api.nvim_create_user_command("TestPythonBridge", test_python_bridge, { desc = "Test Python bridge functionality" })

vim.api.nvim_create_user_command("TestObjectViewer", test_object_viewer, { desc = "Test object viewer functionality" })

vim.api.nvim_create_user_command("TestAll", function()
    print("🧪 Running all manual tests...")
    print("")

    local bridge_ok = test_python_bridge()
    print("")

    local viewer_ok = test_object_viewer()
    print("")

    if bridge_ok and viewer_ok then
        print("🎉 All manual tests passed!")
    else
        print("❌ Some manual tests failed")
    end
end, { desc = "Run all manual tests" })

print("")
print("🧪 Manual Test Commands:")
print("  :TestPythonBridge  - Test Python communication")
print("  :TestObjectViewer  - Test UI components")
print("  :TestAll          - Run all manual tests")
print("")
print("🎯 Quick Test Workflow:")
print("1. :TestAll                    - Verify everything works")
print("2. :PyInspectorToggle          - Open the inspector")
print("3. Execute: x = 42             - Add a variable")
print("4. Press <Enter> on variable   - See detailed view")
print("5. Press 'q' to close         - Close inspector")
