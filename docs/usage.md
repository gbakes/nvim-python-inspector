# Usage Guide

## Basic Workflow

### 1. Opening the Inspector

The Python Inspector can be opened in several ways:

```lua
-- Using the default keymap
<leader>pi

-- Using commands
:PyInspectorToggle

-- Automatically (if configured)
-- Opens when you enter a Python file
```

### 2. Writing and Executing Code

Write Python code in your buffer and execute it:

```python
# Example Python code
import pandas as pd
import numpy as np

# Create some data
data = {
    'Name': ['Alice', 'Bob', 'Charlie', 'Diana'],
    'Age': [25, 30, 35, 28],
    'Score': [85.5, 92.0, 78.5, 88.0]
}

df = pd.DataFrame(data)
scores = np.array([85.5, 92.0, 78.5, 88.0])
mean_score = np.mean(scores)
```

Execute the code:

- **Single line**: Place cursor on line, press `<leader>pe`
- **Selection**: Select text in visual mode, press `<leader>pe`
- **Command**: `:PyInspectorExecute <code>`

### 3. Browsing Variables

Once code is executed, variables appear in the inspector panel:

```
┌─ Python Variables ─┐
│                    │
│ 📦 data [dict]     │
│    🔢 Length: 3    │
│    💭 {'Name': ... │
│                    │
│ 📊 df [DataFrame]  │
│    📏 Shape: 4 × 3 │
│    📋 Cols: Name,  │
│        Age, Score  │
│                    │
│ 🔢 scores [ndarray]│
│    📏 Shape: (4,)  │
│    🏷️ dtype: float64│
│                    │
│ 💯 mean_score      │
│    💭 86.0         │
└────────────────────┘
```

### 4. Inspecting Variables

Press `<Enter>` on any variable to see detailed information:

```
┌─ df Details ─────────────────┐
│ Variable: df                 │
│ Type: pandas.DataFrame       │
│                              │
│ Shape: 4 × 3                 │
│ Columns:                     │
│   • Name (object)            │
│   • Age (int64)              │
│   • Score (float64)          │
│                              │
│ Memory Usage: 296 bytes      │
│                              │
│ Sample Data:                 │
│       Name  Age  Score       │
│ 0    Alice   25   85.5       │
│ 1      Bob   30   92.0       │
│ 2  Charlie   35   78.5       │
│                              │
│ Press 'q' or 'Esc' to close  │
└──────────────────────────────┘
```

## Commands Reference

### Core Commands

| Command                        | Description                 |
| ------------------------------ | --------------------------- |
| `:PyInspectorToggle`           | Toggle the inspector window |
| `:PyInspectorRefresh`          | Manually refresh variables  |
| `:PyInspectorExecute <code>`   | Execute Python code         |
| `:PyInspectorExecuteSelection` | Execute selected text       |

### Inspector Window Controls

| Key       | Action                      |
| --------- | --------------------------- |
| `<Enter>` | Show detailed variable info |
| `r`       | Refresh variables           |
| `q`       | Close inspector window      |
| `j/k`     | Navigate up/down            |
| `gg/G`    | Go to top/bottom            |

### Default Keymaps

| Keymap       | Mode          | Action                 |
| ------------ | ------------- | ---------------------- |
| `<leader>pi` | Normal        | Toggle inspector       |
| `<leader>pe` | Normal/Visual | Execute line/selection |
| `<leader>pr` | Normal        | Refresh variables      |

## Data Type Support

### Basic Python Types

```python
# Numbers
x = 42           # Shows: 💯 x [int] 💭 42
y = 3.14159      # Shows: 💯 y [float] 💭 3.14159
z = 2 + 3j       # Shows: 💯 z [complex] 💭 (2+3j)

# Strings
text = "Hello"   # Shows: 📝 text [str] 🔢 Length: 5

# Collections
lst = [1, 2, 3]  # Shows: 📦 lst [list] 🔢 Length: 3
dct = {'a': 1}   # Shows: 📦 dct [dict] 🔑 Keys: 1
```

### pandas DataFrames

```python
import pandas as pd

df = pd.DataFrame({
    'A': [1, 2, 3],
    'B': ['x', 'y', 'z'],
    'C': [1.1, 2.2, 3.3]
})

# Inspector shows:
# 📊 df [DataFrame]
#    📏 Shape: 3 × 3
#    📋 Cols: A, B, C
#    🧾 Types: int64, object, float64
#    💾 Memory: 168 bytes
```

### NumPy Arrays

```python
import numpy as np

# 1D array
arr1d = np.array([1, 2, 3, 4, 5])
# Shows: 🔢 arr1d [ndarray] 📏 Shape: (5,) 🏷️ int64

# 2D array
arr2d = np.random.rand(3, 4)
# Shows: 🔢 arr2d [ndarray] 📏 Shape: (3, 4) 🏷️ float64

# With statistics for numeric arrays
# Shows additional: 📊 Min: 0.1, Max: 0.9, Mean: 0.5
```

### pandas Series

```python
series = pd.Series([1, 2, 3, 4], name='my_series')
# Shows: 📈 series [Series] 📏 Length: 4 🏷️ int64
```

## Advanced Usage

### Working with Large DataFrames

```python
# For large DataFrames, the inspector shows:
big_df = pd.read_csv('large_file.csv')  # 10,000 rows

# Inspector displays:
# 📊 big_df [DataFrame]
#    📏 Shape: 10000 × 15
#    📋 Cols: col1, col2, col3... (15 total)
#    💾 Memory: 1.2 MB
#    🔍 Press Enter for sample data
```

### Virtual Environments

```python
# The inspector respects your virtual environment
# Make sure to configure the correct Python path:

# In your Neovim config:
require('python-inspector').setup({
  python_path = '/path/to/your/venv/bin/python'
})
```

### Multiple Python Sessions

Each Neovim buffer maintains its own Python session:

```python
# buffer1.py - has variables: x, y, df1
x = 1
df1 = pd.DataFrame({'A': [1, 2]})

# buffer2.py - has different variables: a, b, df2
a = 10
df2 = pd.DataFrame({'B': [3, 4]})
```

## Workflow Examples

### Data Analysis Workflow

```python
# 1. Import libraries
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt

# Execute with <leader>pe - see imports in inspector

# 2. Load data
df = pd.read_csv('data.csv')
# Inspector shows: df [DataFrame] with shape info

# 3. Explore data
df.head()           # Execute line
df.info()           # Execute line
df.describe()       # Execute line

# 4. Clean data
df_clean = df.dropna()
# Inspector shows: df_clean [DataFrame] with new shape

# 5. Analyze
mean_values = df_clean.mean()
# Inspector shows: mean_values [Series] with statistics
```

### Machine Learning Workflow

```python
# 1. Prepare data
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LinearRegression

X = df[['feature1', 'feature2']]
y = df['target']

X_train, X_test, y_train, y_test = train_test_split(X, y)
# Inspector shows all split datasets with shapes

# 2. Train model
model = LinearRegression()
model.fit(X_train, y_train)
# Inspector shows: model [LinearRegression]

# 3. Evaluate
score = model.score(X_test, y_test)
# Inspector shows: score [float] with value
```

### Debugging Workflow

```python
# When debugging, use the inspector to watch variables change:

def debug_function(data):
    # Set breakpoint-like behavior by executing line by line
    processed = data * 2        # Execute - see processed in inspector

    if processed > 10:
        result = processed / 2  # Execute - see result appear
    else:
        result = processed + 1  # Execute - see different result

    return result

# Test with different inputs
test1 = debug_function(3)  # Execute - watch variables change
test2 = debug_function(8)  # Execute - compare with previous run
```

## Tips and Tricks

### 1. Quick Variable Inspection

- Use `r` in the inspector to refresh without executing new code
- Variables are automatically sorted alphabetically
- Private variables (starting with `_`) are hidden by default

### 2. Efficient Code Execution

```python
# Instead of executing the entire file, execute specific sections:

# Execute imports once
import pandas as pd
import numpy as np

# Then execute data processing steps
```
