# Neovim Python Inspector

A bare-bones RStudio-like Python object inspector for Neovim that provides real-time variable browsing, DataFrame inspection, and code execution capabilities.

## Features

- 📦 **Real-time Variable Browser**: Shows all Python variables with types, shapes, and values
- 🔍 **Detailed Object Inspection**: Press Enter on variables to see detailed info
- ⚡ **Code Execution**: Execute Python code directly from Neovim
- 🔄 **Auto-refresh**: Automatically updates as you work
- 🐼 **pandas/NumPy Support**: Special handling for DataFrames and arrays

## Demo

```
┌─ Python Variables ─┐
│                    │
│ 📊 df [DataFrame]  │
│    📏 Shape: 4 × 3 │
│    📋 Cols: Name,  │
│        Age, Score  │
│                    │
│ 🔢 arr [ndarray]   │
│    📏 Shape: (5,)  │
│    🏷️ dtype: float64│
│                    │
│ 💯 mean [float64]  │
│    💭 86.0         │
└────────────────────┘
```

## Quick Start

1. Install with your favorite plugin manager
2. Add to your config: `require('python-inspector').setup()`
3. Open a Python file and press `<leader>pi` to toggle the inspector
4. Execute code with `<leader>pe`

## Installation

### Using lazy.nvim

```lua
{
  'your-username/nvim-python-inspector',
  config = function()
    require('python-inspector').setup({
      auto_refresh = true,
      refresh_delay = 1000,
    })
    -- Optional: Setup default keymaps
    require('python-inspector').setup_keymaps()
  end,
  ft = 'python',
}
```

### Using packer.nvim

```lua
use {
  'your-username/nvim-python-inspector',
  config = function()
    require('python-inspector').setup()
    require('python-inspector').setup_keymaps()
  end,
  ft = 'python'
}
```

### Manual Installation

```bash
cd ~/.config/nvim
git clone https://github.com/your-username/nvim-python-inspector.git lua/python-inspector
```

## Dependencies

### Required

- Neovim 0.8+
- Python 3.7+

### Optional (for enhanced features)

```bash
pip install pandas numpy matplotlib seaborn
```

## Usage

### Commands

- `:PyInspectorToggle` - Toggle the variable browser window
- `:PyInspectorRefresh` - Manually refresh variables
- `:PyInspectorExecute <code>` - Execute Python code
- `:PyInspectorExecuteSelection` - Execute selected code

### Default Keymaps

- `<leader>pi` - Toggle Python Inspector
- `<leader>pe` - Execute current line/selection
- `<leader>pr` - Refresh variables

### Variable Browser Controls

- `<Enter>` - Inspect variable (detailed view)
- `r` - Refresh variables
- `q` - Close window

## Configuration

```lua
require('python-inspector').setup({
  auto_refresh = true,          -- Auto-refresh variables
  refresh_delay = 1000,         -- Delay in ms before refresh
  python_path = 'python3',      -- Python executable path
})
```

## Example Workflow

1. Open a Python file in Neovim
2. Press `<leader>pi` to open the inspector
3. Write some Python code:

   ```python
   import pandas as pd
   import numpy as np

   df = pd.DataFrame({'A': [1, 2, 3], 'B': [4, 5, 6]})
   arr = np.array([1, 2, 3, 4, 5])
   mean_val = np.mean(arr)
   ```

4. Execute with `<leader>pe` or select and execute
5. See variables appear in the inspector panel
6. Press `<Enter>` on `df` to see detailed DataFrame info

## Troubleshooting

### Python Backend Won't Start

- Check that `python3` is in your PATH
- Verify Python dependencies are installed
- Check `:messages` for error details

### Variables Not Updating

- Try manual refresh with `r` in the inspector or `<leader>pr`
- Check that auto_refresh is enabled in config

## Contributing

Pull requests welcome!

### Development Setup

```bash
./scripts/setup_dev.sh
```

### Running Tests

```bash
./scripts/run_tests.sh
```

## License

MIT License - see LICENSE file.
