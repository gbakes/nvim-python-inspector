-- lua/python-inspector/init.lua
local M = {}

local python_bridge = require("python-inspector.python_bridge")
local object_viewer = require("python-inspector.object_viewer")

-- Plugin state
M.config = {
  auto_refresh = true,
  refresh_delay = 1000, -- ms
  python_path = "python3",
}

M.timer = nil

-- Setup the plugin
function M.setup(opts)
  M.config = vim.tbl_deep_extend("force", M.config, opts or {})

  -- Start Python backend
  python_bridge.start_python_backend()

  -- Setup commands
  M.setup_commands()

  -- Setup autocommands for auto-refresh
  if M.config.auto_refresh then
    M.setup_auto_refresh()
  end
end

-- Setup user commands
function M.setup_commands()
  vim.api.nvim_create_user_command("PyInspectorToggle", function()
    M.toggle_object_viewer()
  end, { desc = "Toggle Python object viewer" })

  vim.api.nvim_create_user_command("PyInspectorRefresh", function()
    M.refresh_variables()
  end, { desc = "Refresh Python variables" })

  vim.api.nvim_create_user_command("PyInspectorExecute", function(opts)
    M.execute_python(opts.args)
  end, {
    nargs = "+",
    desc = "Execute Python code",
    complete = 'customlist,v:lua.require("python-inspector").python_complete',
  })

  vim.api.nvim_create_user_command("PyInspectorExecuteSelection", function()
    M.execute_selection()
  end, { desc = "Execute selected Python code" })
end

-- Setup auto-refresh functionality
function M.setup_auto_refresh()
  local group = vim.api.nvim_create_augroup("PythonInspector", { clear = true })

  -- Refresh after text changes in Python files
  vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
    group = group,
    pattern = "*.py",
    callback = function()
      if M.timer then
        vim.fn.timer_stop(M.timer)
      end
      M.timer = vim.fn.timer_start(M.config.refresh_delay, function()
        M.refresh_variables()
      end)
    end,
  })
end

-- Execute Python code from current buffer or selection
function M.execute_selection()
  local mode = vim.fn.mode()
  local lines = {}

  if mode == "v" or mode == "V" then
    -- Visual mode - get selection
    local start_pos = vim.fn.getpos("'<")
    local end_pos = vim.fn.getpos("'>")

    lines = vim.api.nvim_buf_get_lines(0, start_pos[2] - 1, end_pos[2], false)

    if mode == "v" then
      -- Character-wise visual selection
      if #lines == 1 then
        lines[1] = string.sub(lines[1], start_pos[3], end_pos[3])
      else
        lines[1] = string.sub(lines[1], start_pos[3])
        lines[#lines] = string.sub(lines[#lines], 1, end_pos[3])
      end
    end
  else
    -- Normal mode - get current line
    local current_line = vim.api.nvim_get_current_line()
    lines = { current_line }
  end

  local code = table.concat(lines, "\n")
  M.execute_python(code)
end

-- Execute Python code
function M.execute_python(code)
  if not code or code == "" then
    return
  end

  python_bridge.execute_python(code, function(result)
    if result.status == "error" then
      vim.notify("Python error: " .. result.message, vim.log.levels.ERROR)
    else
      vim.notify("Code executed successfully", vim.log.levels.INFO)
      -- Auto-refresh variables after execution
      M.refresh_variables()
    end
  end)
end

-- Refresh variables in the object viewer
function M.refresh_variables()
  python_bridge.get_variables(function(variables)
    if variables then
      object_viewer.update_display(variables)
    end
  end)
end

-- Toggle the object viewer window
function M.toggle_object_viewer()
  object_viewer.toggle()
end

-- Python completion function (basic)
function M.python_complete(arg_lead, cmd_line, cursor_pos)
  -- Basic Python keywords and builtins for completion
  local completions = {
    "print(",
    "len(",
    "range(",
    "str(",
    "int(",
    "float(",
    "list(",
    "dict(",
    "import ",
    "from ",
    "def ",
    "class ",
    "if ",
    "for ",
    "while ",
    "try:",
    "pandas",
    "numpy",
    "matplotlib.pyplot",
    "seaborn",
  }

  local matches = {}
  for _, comp in ipairs(completions) do
    if comp:find("^" .. vim.pesc(arg_lead)) then
      table.insert(matches, comp)
    end
  end

  return matches
end

-- Setup default keymaps (optional)
function M.setup_keymaps()
  local opts = { noremap = true, silent = true }

  -- Toggle object viewer
  vim.keymap.set(
    "n",
    "<leader>pi",
    M.toggle_object_viewer,
    vim.tbl_extend("force", opts, { desc = "Toggle Python Inspector" })
  )

  -- Execute current line/selection
  vim.keymap.set(
    "n",
    "<leader>pe",
    M.execute_selection,
    vim.tbl_extend("force", opts, { desc = "Execute Python line" })
  )
  vim.keymap.set(
    "v",
    "<leader>pe",
    M.execute_selection,
    vim.tbl_extend("force", opts, { desc = "Execute Python selection" })
  )

  -- Refresh variables
  vim.keymap.set(
    "n",
    "<leader>pr",
    M.refresh_variables,
    vim.tbl_extend("force", opts, { desc = "Refresh Python variables" })
  )
end

return M
