local M = {}

-- Check if a window is valid and visible
function M.is_window_valid(win)
    return win and vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_config(win).relative ~= ""
end

-- Check if a buffer is valid
function M.is_buffer_valid(buf)
    return buf and vim.api.nvim_buf_is_valid(buf)
end

-- Get visual selection range
function M.get_visual_selection()
    local start_pos = vim.fn.getpos("'<")
    local end_pos = vim.fn.getpos("'>")

    if start_pos[2] == 0 or end_pos[2] == 0 then
        return nil
    end

    local lines = vim.api.nvim_buf_get_lines(0, start_pos[2] - 1, end_pos[2], false)

    if #lines == 0 then
        return nil
    end

    -- Handle character-wise selection
    if vim.fn.mode() == "v" then
        if #lines == 1 then
            lines[1] = string.sub(lines[1], start_pos[3], end_pos[3])
        else
            lines[1] = string.sub(lines[1], start_pos[3])
            lines[#lines] = string.sub(lines[#lines], 1, end_pos[3])
        end
    end

    return table.concat(lines, "\n")
end

-- Truncate string with ellipsis
function M.truncate_string(str, max_length)
    if not str then
        return ""
    end
    if #str <= max_length then
        return str
    end
    return string.sub(str, 1, max_length - 3) .. "..."
end

-- Format file size
function M.format_bytes(bytes)
    if not bytes or bytes == 0 then
        return "0 B"
    end

    local units = { "B", "KB", "MB", "GB" }
    local size = bytes
    local unit_index = 1

    while size >= 1024 and unit_index < #units do
        size = size / 1024
        unit_index = unit_index + 1
    end

    return string.format("%.1f %s", size, units[unit_index])
end

-- Validate Python code syntax (basic check)
function M.is_valid_python_syntax(code)
    -- Basic checks for common syntax errors
    if not code or code == "" then
        return false
    end

    -- Check for balanced parentheses, brackets, braces
    local stack = {}
    local pairs = { ["("] = ")", ["["] = "]", ["{"] = "}" }
    local closing = { [")"] = "(", ["]"] = "[", ["}"] = "{" }

    for i = 1, #code do
        local char = code:sub(i, i)
        if pairs[char] then
            table.insert(stack, char)
        elseif closing[char] then
            if #stack == 0 or stack[#stack] ~= closing[char] then
                return false
            end
            table.remove(stack)
        end
    end

    return #stack == 0
end

-- Create a simple notification
function M.notify(message, level)
    level = level or vim.log.levels.INFO
    vim.notify("[Python Inspector] " .. message, level)
end

-- Debounce function calls
function M.debounce(func, delay)
    local timer = nil
    return function(...)
        local args = { ... }
        if timer then
            vim.fn.timer_stop(timer)
        end
        timer = vim.fn.timer_start(delay, function()
            func(unpack(args))
        end)
    end
end

return M
