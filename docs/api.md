# API Documentation

## Main Module: `python-inspector`

### setup(config)

Initialize the Python Inspector plugin.

**Parameters:**

- `config` (table, optional): Configuration options

**Example:**

```lua
require('python-inspector').setup({
  auto_refresh = true,
  refresh_delay = 1000,
  python_path = 'python3'
})
```

**Configuration Options:**

| Option          | Type    | Default     | Description                            |
| --------------- | ------- | ----------- | -------------------------------------- |
| `auto_refresh`  | boolean | `true`      | Auto-refresh variables on text changes |
| `refresh_delay` | number  | `1000`      | Delay in ms before auto-refresh        |
| `python_path`   | string  | `'python3'` | Path to Python executable              |

### setup_keymaps()

Setup default keymaps for the plugin.

**Default Keymaps:**

- `<leader>pi` - Toggle inspector
- `<leader>pe` - Execute line/selection
- `<leader>pr` - Refresh variables

**Example:**

```lua
require('python-inspector').setup_keymaps()
```

### toggle_object_viewer()

Toggle the object viewer window.

**Example:**

```lua
vim.keymap.set('n', '<F9>', require('python-inspector').toggle_object_viewer)
```

### execute_python(code)

Execute Python code.

**Parameters:**

- `code` (string): Python code to execute

**Example:**

```lua
require('python-inspector').execute_python('x = 42')
```

### execute_selection()

Execute the current selection or line.

**Example:**

```lua
vim.keymap.set('v', '<leader>e', require('python-inspector').execute_selection)
```

### refresh_variables()

Manually refresh variables in the object viewer.

**Example:**

```lua
require('python-inspector').refresh_variables()
```

---

## Python Bridge Module: `python-inspector.python_bridge`

### start_python_backend()

Start the Python backend process.

**Returns:**

- `boolean`: Success status

**Example:**

```lua
local bridge = require('python-inspector.python_bridge')
local success = bridge.start_python_backend()
```

### stop_python_backend()

Stop the Python backend process.

**Example:**

```lua
bridge.stop_python_backend()
```

### restart_python_backend()

Restart the Python backend process.

**Example:**

```lua
bridge.restart_python_backend()
```

### execute_python(code, callback)

Execute Python code via the backend.

**Parameters:**

- `code` (string): Python code to execute
- `callback` (function, optional): Callback function for results

**Callback Parameters:**

- `result` (table): Execution result
- `error` (string, optional): Error message if execution failed

**Example:**

```lua
bridge.execute_python('x = 42', function(result, error)
  if error then
    print('Error:', error)
  else
    print('Success:', result.status)
  end
end)
```

### get_variables(callback)

Get all variables from the Python backend.

**Parameters:**

- `callback` (function): Callback function for results

**Callback Parameters:**

- `variables` (table): Dictionary of variable information

**Example:**

```lua
bridge.get_variables(function(variables)
  for name, info in pairs(variables) do
    print(name, info.type, info.repr)
  end
end)
```

### get_variable_detail(var_name, callback)

Get detailed information about a specific variable.

**Parameters:**

- `var_name` (string): Variable name
- `callback` (function): Callback function for results

**Example:**

```lua
bridge.get_variable_detail('df', function(detail)
  if detail then
    print('Shape:', table.concat(detail.shape, 'x'))
  end
end)
```

### clear_variables(callback)

Clear all user-defined variables.

**Parameters:**

- `callback` (function, optional): Callback function for results

**Example:**

```lua
bridge.clear_variables(function(result)
  print('Cleared variables:', table.concat(result.cleared, ', '))
end)
```

---

## Object Viewer Module: `python-inspector.object_viewer`

### create_window()

Create the object viewer floating window.

**Example:**

```lua
local viewer = require('python-inspector.object_viewer')
viewer.create_window()
```

### close()

Close the object viewer window.

**Example:**

```lua
viewer.close()
```

### toggle()

Toggle the object viewer window.

**Example:**

```lua
viewer.toggle()
```

### update_display(variables)

Update the display with new variable information.

**Parameters:**

- `variables` (table): Dictionary of variable information

**Variable Information Structure:**

```lua
{
  variable_name = {
    type = "str",           -- Variable type
    repr = "'hello'",       -- String representation
    length = 5,             -- Length (if applicable)
    shape = {3, 4},         -- Shape for arrays/DataFrames
    columns = {"A", "B"},   -- Column names for DataFrames
    dtypes = {...},         -- Data types for DataFrames
    -- ... other type-specific fields
  }
}
```

**Example:**

```lua
local variables = {
  x = { type = "int", repr = "42", value = 42 },
  df = { type = "DataFrame", shape = {3, 2}, columns = {"A", "B"} }
}
viewer.update_display(variables)
```

### get_current_variable()

Get the variable name under the cursor.

**Returns:**

- `string|nil`: Variable name or nil if none

**Example:**

```lua
local var_name = viewer.get_current_variable()
if var_name then
  print('Current variable:', var_name)
end
```

### show_variable_detail(var_name, info)

Show detailed view of a variable in a popup.

**Parameters:**

- `var_name` (string): Variable name
- `info` (table): Variable information

**Example:**

```lua
viewer.show_variable_detail('df', {
  type = 'DataFrame',
  shape = {4, 3},
  columns = {'Name', 'Age', 'Score'}
})
```

---

## Utils Module: `python-inspector.utils`

### is_window_valid(win)

Check if a window is valid and visible.

**Parameters:**

- `win` (number): Window handle

**Returns:**

- `boolean`: True if window is valid

### is_buffer_valid(buf)

Check if a buffer is valid.

**Parameters:**

- `buf` (number): Buffer handle

**Returns:**

- `boolean`: True if buffer is valid

### get_visual_selection()

Get the current visual selection as text.

**Returns:**

- `string|nil`: Selected text or nil

### truncate_string(str, max_length)

Truncate a string with ellipsis.

**Parameters:**

- `str` (string): String to truncate
- `max_length` (number): Maximum length

**Returns:**

- `string`: Truncated string

### format_bytes(bytes)

Format byte count as human-readable string.

**Parameters:**

- `bytes` (number): Number of bytes

**Returns:**

- `string`: Formatted string (e.g., "1.2 KB")

### is_valid_python_syntax(code)

Basic Python syntax validation.

**Parameters:**

- `code` (string): Python code

**Returns:**

- `boolean`: True if syntax appears valid

### notify(message, level)

Show a notification with plugin prefix.

**Parameters:**

- `message` (string): Notification message
- `level` (number, optional): Log level (vim.log.levels)

### debounce(func, delay)

Create a debounced version of a function.

**Parameters:**

- `func` (function): Function to debounce
- `delay` (number): Delay in milliseconds

**Returns:**

- `function`: Debounced function

---

## Python Backend API

The Python backend communicates via JSON messages over stdin/stdout.

### Request Format

```json
{
  "id": "unique_request_id",
  "action": "action_name",
  "...": "additional_parameters"
}
```

### Response Format

```json
{
  "id": "request_id",
  "status": "success|error",
  "...": "response_data"
}
```

### Actions

#### execute

Execute Python code.

**Request:**

```json
{
  "action": "execute",
  "code": "x = 42\nprint(x)"
}
```

**Response:**

```json
{
  "status": "success",
  "stdout": "42\n",
  "stderr": ""
}
```

#### get_variables

Get all variables.

**Request:**

```json
{
  "action": "get_variables"
}
```

**Response:**

```json
{
  "status": "success",
  "variables": {
    "x": {
      "type": "int",
      "repr": "42",
      "value": 42
    }
  }
}
```

#### get_variable_detail

Get detailed variable information.

**Request:**

```json
{
  "action": "get_variable_detail",
  "variable": "df"
}
```

**Response:**

```json
{
  "status": "success",
  "detail": {
    "type": "DataFrame",
    "shape": [3, 2],
    "columns": ["A", "B"],
    "sample": [
      { "A": 1, "B": 4 },
      { "A": 2, "B": 5 }
    ]
  }
}
```

#### clear

Clear all user variables.

**Request:**

```json
{
  "action": "clear"
}
```

**Response:**

```json
{
  "status": "success",
  "cleared": ["x", "y", "df"]
}
```

---

## Events and Hooks

### Auto-refresh Events

The plugin automatically refreshes variables on:

- `TextChanged` - After text changes
- `TextChangedI` - After text changes in insert mode

### Custom Hooks

You can add custom hooks for variable updates:

```lua
-- Hook into variable refresh
local original_refresh = require('python-inspector').refresh_variables
require('python-inspector').refresh_variables = function()
  -- Custom logic before refresh
  print('Refreshing variables...')

  -- Call original function
  original_refresh()

  -- Custom logic after refresh
  print('Variables refreshed!')
end
```

---

## Error Handling

### Common Error Types

1. **Python Backend Errors**
   - Backend not started
   - Python execution errors
   - Communication errors

2. **UI Errors**
   - Window creation failures
   - Buffer update errors

3. **Configuration Errors**
   - Invalid Python path
   - Invalid configuration options

### Error Callbacks

Most functions accept error callbacks:

```lua
bridge.execute_python('invalid syntax', function(result, error)
  if error then
    vim.notify('Execution failed: ' .. error, vim.log.levels.ERROR)
  end
end)
```

---

## Extension Points

### Custom Variable Formatters

You can extend the Python backend to handle custom types:

```python
# In inspector_backend.py, extend _get_object_info()
def _get_object_info(self, name, obj):
    # ... existing code ...

    # Custom type handling
    if isinstance(obj, MyCustomType):
        info.update({
            'custom_field': obj.get_custom_info(),
            'special_display': str(obj)
        })

    return info
```

### Custom UI Elements

Extend the object viewer with custom display logic:

```lua
-- Override update_display for custom formatting
local original_update = require('python-inspector.object_viewer').update_display
require('python-inspector.object_viewer').update_display = function(variables)
  -- Add custom variable filtering/formatting
  local filtered_vars = {}
  for name, info in pairs(variables) do
    if not name:match('^temp_') then  -- Skip temp variables
      filtered_vars[name] = info
    end
  end

  original_update(filtered_vars)
end
```
