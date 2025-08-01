local M = {}

M.buf = nil
M.win = nil
M.variables = {}

-- Create the object viewer window
function M.create_window()
    if M.win and vim.api.nvim_win_is_valid(M.win) then
        return
    end

    -- Create buffer if it doesn't exist
    if not M.buf or not vim.api.nvim_buf_is_valid(M.buf) then
        M.buf = vim.api.nvim_create_buf(false, true)
        vim.api.nvim_buf_set_option(M.buf, "buftype", "nofile")
        vim.api.nvim_buf_set_option(M.buf, "swapfile", false)
        vim.api.nvim_buf_set_name(M.buf, "Python Variables")
    end

    -- Window configuration
    local width = math.floor(vim.o.columns * 0.3)
    local height = math.floor(vim.o.lines * 0.8)

    local opts = {
        style = "minimal",
        relative = "editor",
        width = width,
        height = height,
        row = 2,
        col = vim.o.columns - width - 2,
        border = "rounded",
        title = " Python Variables ",
        title_pos = "center",
    }

    M.win = vim.api.nvim_open_win(M.buf, false, opts)

    -- Set window options
    vim.api.nvim_win_set_option(M.win, "wrap", false)
    vim.api.nvim_win_set_option(M.win, "cursorline", true)

    -- Set up keymaps for the window
    M.setup_keymaps()
end

-- Update the display with current variables
function M.update_display(variables)
    if not M.buf or not vim.api.nvim_buf_is_valid(M.buf) then
        return
    end

    M.variables = variables
    local lines = {}

    -- Header
    table.insert(lines, "┌─ Python Variables ─┐")
    table.insert(lines, "")

    -- Sort variables by name
    local sorted_vars = {}
    for name, info in pairs(variables) do
        table.insert(sorted_vars, { name = name, info = info })
    end
    table.sort(sorted_vars, function(a, b)
        return a.name < b.name
    end)

    -- Display each variable
    for _, var in ipairs(sorted_vars) do
        local name = var.name
        local info = var.info

        -- Variable name and type
        local type_str = string.format("[%s]", info.type)
        table.insert(lines, string.format("📦 %s %s", name, type_str))

        -- Shape info for arrays/dataframes
        if info.shape then
            local shape_str = table.concat(info.shape, " × ")
            table.insert(lines, string.format("   📏 Shape: %s", shape_str))
        end

        -- Column info for DataFrames
        if info.columns then
            local col_count = #info.columns
            if col_count <= 5 then
                table.insert(lines, string.format("   📊 Cols: %s", table.concat(info.columns, ", ")))
            else
                local preview_cols = {}
                for i = 1, 3 do
                    table.insert(preview_cols, info.columns[i])
                end
                table.insert(
                    lines,
                    string.format("   📊 Cols: %s... (%d total)", table.concat(preview_cols, ", "), col_count)
                )
            end
        end

        -- Value preview (truncated)
        if info.repr and #info.repr < 50 then
            table.insert(lines, string.format("   💭 %s", info.repr))
        elseif info.repr then
            table.insert(lines, string.format("   💭 %s...", string.sub(info.repr, 1, 40)))
        end

        table.insert(lines, "")
    end

    if #sorted_vars == 0 then
        table.insert(lines, "No variables defined yet.")
        table.insert(lines, "")
        table.insert(lines, "Execute some Python code to see variables here!")
    end

    -- Footer with help
    table.insert(lines, "")
    table.insert(lines, "┌─ Controls ─┐")
    table.insert(lines, "<Enter> - Inspect variable")
    table.insert(lines, "r - Refresh")
    table.insert(lines, "q - Close")

    -- Update buffer
    vim.api.nvim_buf_set_option(M.buf, "modifiable", true)
    vim.api.nvim_buf_set_lines(M.buf, 0, -1, false, lines)
    vim.api.nvim_buf_set_option(M.buf, "modifiable", false)
end

-- Setup keymaps for the object viewer
function M.setup_keymaps()
    local opts = { noremap = true, silent = true, buffer = M.buf }

    -- Close window
    vim.keymap.set("n", "q", function()
        M.close()
    end, opts)

    -- Refresh variables
    vim.keymap.set("n", "r", function()
        require("python-inspector").refresh_variables()
    end, opts)

    -- Inspect variable (show detailed view)
    vim.keymap.set("n", "<CR>", function()
        M.inspect_current_variable()
    end, opts)
end

-- Get variable name under cursor
function M.get_current_variable()
    if not M.win or not vim.api.nvim_win_is_valid(M.win) then
        return nil
    end

    local cursor = vim.api.nvim_win_get_cursor(M.win)
    local line_num = cursor[1]
    local lines = vim.api.nvim_buf_get_lines(M.buf, 0, -1, false)

    if line_num > #lines then
        return nil
    end

    local line = lines[line_num]
    -- Look for variable name pattern: "📦 variable_name [type]"
    local var_name = line:match("📦 ([%w_]+)")

    return var_name
end

-- Show detailed view of a variable
function M.inspect_current_variable()
    local var_name = M.get_current_variable()
    if not var_name or not M.variables[var_name] then
        return
    end

    local info = M.variables[var_name]

    -- Create detailed view in a new floating window
    M.show_variable_detail(var_name, info)
end

-- Show detailed variable information
function M.show_variable_detail(var_name, info)
    local detail_buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_option(detail_buf, "buftype", "nofile")

    local lines = {}
    table.insert(lines, string.format("Variable: %s", var_name))
    table.insert(lines, string.format("Type: %s", info.type))
    table.insert(lines, "")

    if info.shape then
        table.insert(lines, string.format("Shape: %s", table.concat(info.shape, " × ")))
    end

    if info.columns then
        table.insert(lines, "Columns:")
        for _, col in ipairs(info.columns) do
            table.insert(lines, string.format("  - %s", col))
        end
    end

    if info.dtypes then
        table.insert(lines, "")
        table.insert(lines, "Data Types:")
        for col, dtype in pairs(info.dtypes) do
            table.insert(lines, string.format("  %s: %s", col, dtype))
        end
    end

    table.insert(lines, "")
    table.insert(lines, "Representation:")
    table.insert(lines, info.repr or "N/A")

    vim.api.nvim_buf_set_lines(detail_buf, 0, -1, false, lines)
    vim.api.nvim_buf_set_option(detail_buf, "modifiable", false)

    -- Create floating window for detail view
    local width = math.min(80, vim.o.columns - 10)
    local height = math.min(#lines + 4, vim.o.lines - 10)

    local detail_win = vim.api.nvim_open_win(detail_buf, true, {
        style = "minimal",
        relative = "editor",
        width = width,
        height = height,
        row = math.floor((vim.o.lines - height) / 2),
        col = math.floor((vim.o.columns - width) / 2),
        border = "rounded",
        title = string.format(" %s Details ", var_name),
        title_pos = "center",
    })

    -- Close on q or Escape
    vim.keymap.set("n", "q", function()
        vim.api.nvim_win_close(detail_win, true)
    end, { buffer = detail_buf })

    vim.keymap.set("n", "<Esc>", function()
        vim.api.nvim_win_close(detail_win, true)
    end, { buffer = detail_buf })
end

-- Toggle the object viewer window
function M.toggle()
    if M.win and vim.api.nvim_win_is_valid(M.win) then
        M.close()
    else
        M.create_window()
        -- Refresh variables when opening
        require("python-inspector").refresh_variables()
    end
end

-- Close the object viewer
function M.close()
    if M.win and vim.api.nvim_win_is_valid(M.win) then
        vim.api.nvim_win_close(M.win, true)
        M.win = nil
    end
end

return M
