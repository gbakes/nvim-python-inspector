-- lua/python-inspector/python_bridge.lua
local M = {}

M.python_job = nil
M.callbacks = {}
M.output_buffer = ""
M.is_ready = false

-- Get the path to the Python backend script
local function get_backend_path()
    local script_dir = debug.getinfo(1, "S").source:sub(2):match("(.*/)")
    return script_dir .. "../../python/inspector_backend.py"
end

-- Start the Python backend process
function M.start_python_backend()
    if M.python_job <= 0 then
        vim.notify("Failed to start Python backend", vim.log.levels.ERROR)
        M.python_job = nil
        return false
    end

    vim.notify("Python Inspector backend started", vim.log.levels.INFO)
    return true
end

-- Handle output from Python backend
function M.on_python_output(job_id, data, event)
    if not data then return end

    for _, line in ipairs(data) do
        if line and line ~= "" then
            M.output_buffer = M.output_buffer .. line

            -- Try to parse complete JSON messages
            local start_pos = 1
            while true do
                local json_start = M.output_buffer:find("{", start_pos)
                if not json_start then break end

                -- Find matching closing brace
                local brace_count = 0
                local json_end = nil
                for i = json_start, #M.output_buffer do
                    local char = M.output_buffer:sub(i, i)
                    if char == "{" then
                        brace_count = brace_count + 1
                    elseif char == "}" then
                        brace_count = brace_count - 1
                        if brace_count == 0 then
                            json_end = i
                            break
                        end
                    end
                end

                if json_end then
                    local json_str = M.output_buffer:sub(json_start, json_end)
                    M.output_buffer = M.output_buffer:sub(json_end + 1)
                    start_pos = 1

                    -- Parse and handle the JSON response
                    M.handle_json_response(json_str)
                else
                    break
                end
            end
        end
    end
end

-- Handle JSON response from Python
function M.handle_json_response(json_str)
    local success, response = pcall(vim.fn.json_decode, json_str)
    if not success then
        vim.notify("Failed to parse Python response: " .. json_str, vim.log.levels.ERROR)
        return
    end

    -- Handle ready signal
    if response.status == 'ready' then
        M.is_ready = true
        vim.notify("Python Inspector ready", vim.log.levels.INFO)
        return
    end

    -- Handle responses with callbacks
    local request_id = response.id
    if request_id and M.callbacks[request_id] then
        local callback = M.callbacks[request_id]
        M.callbacks[request_id] = nil

        -- Call the callback with the appropriate data
        if response.status == 'success' then
            if response.variables then
                callback(response.variables)
            elseif response.detail then
                callback(response.detail)
            else
                callback(response)
            end
        else
            callback(nil, response.message or "Unknown error")
        end
    end
end

-- Handle stderr from Python backend
function M.on_python_error(job_id, data, event)
    if data and #data > 0 then
        for _, line in ipairs(data) do
            if line and line ~= "" then
                vim.notify("Python backend error: " .. line, vim.log.levels.ERROR)
            end
        end
    end
end

-- Handle Python backend exit
function M.on_python_exit(job_id, exit_code, event)
    M.python_job = nil
    M.is_ready = false
    M.callbacks = {}

    if exit_code ~= 0 then
        vim.notify("Python backend exited with code: " .. exit_code, vim.log.levels.ERROR)
    else
        vim.notify("Python backend stopped", vim.log.levels.INFO)
    end
end

-- Send request to Python backend
function M.send_request(request, callback)
    if not M.python_job then
        if callback then
            callback(nil, "Python backend not running")
        end
        return
    end

    if not M.is_ready then
        if callback then
            callback(nil, "Python backend not ready")
        end
        return
    end

    local request_id = tostring(vim.fn.localtime() * 1000 + math.random(1000))
    request.id = request_id

    if callback then
        M.callbacks[request_id] = callback
    end

    local json_request = vim.fn.json_encode(request)
    vim.fn.chansend(M.python_job, json_request .. '\n')
end

-- Execute Python code
function M.execute_python(code, callback)
    M.send_request({
        action = "execute",
        code = code
    }, callback)
end

-- Get all variables
function M.get_variables(callback)
    M.send_request({
        action = "get_variables"
    }, callback)
end

-- Get detailed info for a specific variable
function M.get_variable_detail(var_name, callback)
    M.send_request({
        action = "get_variable_detail",
        variable = var_name
    }, callback)
end

-- Clear all user variables
function M.clear_variables(callback)
    M.send_request({
        action = "clear"
    }, callback)
end

-- Stop the Python backend
function M.stop_python_backend()
    if M.python_job then
        vim.fn.jobstop(M.python_job)
        M.python_job = nil
        M.is_ready = false
        M.callbacks = {}
    end
end

-- Restart the Python backend
function M.restart_python_backend()
    M.stop_python_backend()
    vim.defer_fn(function()
        M.start_python_backend()
    end, 500)
end

return Mjob then
        return
    end

    local backend_path = get_backend_path()

    M.python_job = vim.fn.jobstart({
        'python3', '-u', backend_path
    }, {
        on_stdout = M.on_python_output,
        on_stderr = M.on_python_error,
        on_exit = M.on_python_exit,
        stdout_buffered = false,
        stderr_buffered = false,
    })

    if M.python_
