# Installation Guide

## Requirements

### System Requirements

- **Neovim**: 0.8.0 or later
- **Python**: 3.7 or later
- **Operating System**: Linux, macOS, or Windows with WSL

### Python Dependencies

#### Required

```bash
# Basic functionality
pip install json sys traceback inspect io contextlib typing
```

#### Optional (Recommended)

```bash
# For enhanced data science features
pip install pandas numpy matplotlib seaborn plotly
```

## Installation Methods

### 1. Using lazy.nvim (Recomme

```lua
-- In your lazy.nvim setup
{
  'your-username/nvim-python-inspector',
  dependencies = {
    -- Optional: for better testing support
    'nvim-lua/plenary.nvim',
  },
  config = function()
    require('python-inspector').setup({
      -- Configuration options
      auto_refresh = true,
      refresh_delay = 1000,
      python_path = 'python3',
    })

    -- Setup default keymaps
    require('python-inspector').setup_keymaps()
  end,
  -- Only load for Python files
  ft = 'python',
  -- Or load on command
  cmd = {
    'PyInspectorToggle',
    'PyInspectorRefresh',
    'PyInspectorExecute',
  },
}
```

### 2. Using packer.nvim

```lua
-- In your packer setup
use {
  'your-username/nvim-python-inspector',
  config = function()
    require('python-inspector').setup()
    require('python-inspector').setup_keymaps()
  end,
  ft = 'python',
}
```

### 3. Using vim-plug

```vim
" In your vimrc/init.vim
Plug 'your-username/nvim-python-inspector'

" Add this to your init.lua or in a lua heredoc
lua << EOF
require('python-inspector').setup()
require('python-inspector').setup_keymaps()
EOF
```

### 4. Manual Installation

```bash
# Navigate to your Neovim configuration directory
cd ~/.config/nvim

# Clone the repository
git clone https://github.com/your-username/nvim-python-inspector.git

# Create a symlink or move files to the right location
ln -s $(pwd)/nvim-python-inspector/lua/python-inspector lua/python-inspector
ln -s $(pwd)/nvim-python-inspector/python python
ln -s $(pwd)/nvim-python-inspector/plugin plugin/python-inspector.lua
```

Then add to your `init.lua`:

```lua
require('python-inspector').setup()
require('python-inspector').setup_keymaps()
```

## Configuration

### Basic Configuration

```lua
require('python-inspector').setup({
  -- Auto-refresh variables when code changes
  auto_refresh = true,

  -- Delay in milliseconds before auto-refresh
  refresh_delay = 1000,

  -- Python executable path
  python_path = 'python3',

  -- Window configuration
  window = {
    width = 0.3,  -- 30% of screen width
    height = 0.8, -- 80% of screen height
    position = 'right', -- 'left', 'right', 'top', 'bottom'
  },

  -- Variable display options
  display = {
    max_string_length = 100,
    max_list_items = 10,
    show_private_vars = false,
  },
})
```

### Advanced Configuration

```lua
require('python-inspector').setup({
  -- Custom Python path (useful for virtual environments)
  python_path = '/path/to/your/venv/bin/python',

  -- Custom keymaps (set to false to disable defaults)
  keymaps = {
    toggle = '<leader>pi',
    execute_line = '<leader>pe',
    execute_selection = '<leader>pe',
    refresh = '<leader>pr',
    clear_variables = '<leader>pc',
  },

  -- Auto-commands
  autocmds = {
    -- Disable auto-refresh for large files
    auto_refresh_max_lines = 1000,

    -- File patterns to enable the inspector
    file_patterns = {'*.py', '*.pyi'},
  },

  -- UI customization
  ui = {
    border = 'rounded', -- 'single', 'double', 'rounded', 'solid', 'shadow'
    transparency = 0,   -- 0-100, window transparency
    icons = {
      variable = '📦',
      dataframe = '📊',
      array = '🔢',
      function = '🔧',
      class = '🏗️',
    },
  },
})
```

## Verification

After installation, verify everything works:

1. **Open a Python file**:

   ```bash
   nvim test.py
   ```

2. **Test the inspector**:

   ```python
   # In the Python file
   import pandas as pd
   df = pd.DataFrame({'A': [1, 2, 3]})
   ```

3. **Toggle the inspector**:
   - Press `<leader>pi` (default keymap)
   - Or run `:PyInspectorToggle`

4. **Execute the code**:
   - Select the lines and press `<leader>pe`
   - Or run `:PyInspectorExecuteSelection`

5. **Check the inspector panel**:
   - You should see the `df` variable listed
   - Press `<Enter>` on it to see details

## Troubleshooting

### Common Issues

#### Python Backend Won't Start

```bash
# Check Python availability
python3 --version

# Check if Python can import required modules
python3 -c "import json, sys, traceback"

# For data science features
python3 -c "import pandas, numpy"
```

#### Plugin Not Loading

- Check that you have Neovim 0.8+: `nvim --version`
- Verify the plugin files are in the correct location
- Check for errors: `:messages` in Neovim

#### Variables Not Showing

- Try manual refresh: `:PyInspectorRefresh`
- Check Python code is executing: look for error messages
- Ensure you're in a Python file (`:set filetype=python`)

#### Permission Errors

```bash
# Make sure the Python script is executable
chmod +x ~/.config/nvim/lua/python-inspector/python/inspector_backend.py
```

### Getting Help

1. **Check logs**: Look at `:messages` in Neovim for error details
2. **Enable debug mode**: Set `vim.g.python_inspector_debug = true`
3. **Test manually**: Try executing Python code directly with `:PyInspectorExecute print("test")`

### Virtual Environments

To use with a specific virtual environment:

```lua
-- Method 1: Set python_path to your venv
require('python-inspector').setup({
  python_path = '/path/to/your/venv/bin/python'
})

-- Method 2: Use environment variable
-- Set PYTHON_INSPECTOR_PATH in your shell
require('python-inspector').setup({
  python_path = vim.fn.getenv('PYTHON_INSPECTOR_PATH') or 'python3'
})

-- Method 3: Auto-detect from current directory
local function find_python()
  -- Look for venv in current directory
  if vim.fn.isdirectory('./venv/bin') == 1 then
    return './venv/bin/python'
  elseif vim.fn.isdirectory('./.venv/bin') == 1 then
    return './.venv/bin/python'
  else
    return 'python3'
  end
end

require('python-inspector').setup({
  python_path = find_python()
})
```
