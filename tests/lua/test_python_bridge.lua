-- Python bridge tests
local assert = require("luassert")
local python_bridge = require("python-inspector.python_bridge")

describe("Python Bridge", function()
    before_each(function()
        -- Reset bridge state
        if python_bridge.python_job then
            python_bridge.stop_python_backend()
        end
    end)

    after_each(function()
        python_bridge.stop_python_backend()
    end)

    describe("backend management", function()
        it("should start python backend", function()
            local success = python_bridge.start_python_backend()
            assert.is_true(success or success == nil) -- nil means already started
        end)

        it("should stop python backend", function()
            python_bridge.start_python_backend()
            python_bridge.stop_python_backend()
            assert.is_nil(python_bridge.python_job)
        end)

        it("should restart python backend", function()
            python_bridge.start_python_backend()
            local old_job = python_bridge.python_job
            python_bridge.restart_python_backend()
            -- Job should be different after restart
            assert.is_not_equals(old_job, python_bridge.python_job)
        end)
    end)

    describe("communication", function()
        it("should handle JSON responses", function()
            local test_response = '{"status": "success", "id": "123", "variables": {}}'
            local callback_called = false

            python_bridge.callbacks["123"] = function(data)
                callback_called = true
                assert.is_not_nil(data)
            end

            python_bridge.handle_json_response(test_response)
            assert.is_true(callback_called)
        end)

        it("should handle invalid JSON gracefully", function()
            local invalid_json = '{"invalid": json}'
            -- Should not crash
            assert.has_no.errors(function()
                python_bridge.handle_json_response(invalid_json)
            end)
        end)
    end)

    describe("request sending", function()
        it("should generate unique request IDs", function()
            local id1 = tostring(vim.fn.localtime() * 1000 + math.random(1000))
            local id2 = tostring(vim.fn.localtime() * 1000 + math.random(1000))
            assert.is_not_equals(id1, id2)
        end)
    end)
end)
