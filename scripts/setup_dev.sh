#!/bin/bash

# Development setup script for nvim-python-inspector

set -e

echo "🛠️  Setting up nvim-python-inspector development environment..."

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_status() {
    printf "${BLUE}[INFO]${NC} %s\n" "$1"
}

print_success() {
    printf "${GREEN}[SUCCESS]${NC} %s\n" "$1"
}

print_warning() {
    printf "${YELLOW}[WARNING]${NC} %s\n" "$1"
}

print_error() {
    printf "${RED}[ERROR]${NC} %s\n" "$1"
}

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

print_status "Setting up development environment in: $PROJECT_DIR"
cd "$PROJECT_DIR"

# Parse command line arguments
SKIP_PYTHON=false
SKIP_LUA=false
SKIP_DEPS=false
CREATE_VENV=false

while [[ $# -gt 0 ]]; do
    case $1 in
    --skip-python)
        SKIP_PYTHON=true
        shift
        ;;
    --skip-lua)
        SKIP_LUA=true
        shift
        ;;
    --skip-deps)
        SKIP_DEPS=true
        shift
        ;;
    --create-venv)
        CREATE_VENV=true
        shift
        ;;
    -h | --help)
        echo "Usage: $0 [OPTIONS]"
        echo "Options:"
        echo "  --skip-python    Skip Python dependency installation"
        echo "  --skip-lua       Skip Lua dependency installation"
        echo "  --skip-deps      Skip all dependency installation"
        echo "  --create-venv    Create a virtual environment if none exists"
        echo "  -h, --help       Show this help"
        exit 0
        ;;
    *)
        print_error "Unknown option: $1"
        exit 1
        ;;
    esac
done

# Check system requirements
print_status "Checking system requirements..."

# Check Neovim
if command -v nvim &>/dev/null; then
    NVIM_VERSION=$(nvim --version | head -n1 | grep -o 'v[0-9]\+\.[0-9]\+\.[0-9]\+')
    print_success "Neovim found: $NVIM_VERSION"
else
    print_error "Neovim not found. Please install Neovim 0.8+ first."
    exit 1
fi

# Create virtual environment if requested
create_virtual_env() {
    if [[ "$CREATE_VENV" == "true" ]] && [[ -z "$VIRTUAL_ENV" ]]; then
        # Check if virtual environment already exists
        if [[ -f "./venv/bin/python" ]]; then
            print_status "Virtual environment already exists at ./venv"
            return 0
        fi
        
        print_status "Creating virtual environment..."
        if command -v python3 &>/dev/null; then
            if python3 -m venv venv; then
                print_success "Virtual environment created at ./venv"
                print_status "To activate it, run: source venv/bin/activate"
            else
                print_error "Failed to create virtual environment"
                exit 1
            fi
        else
            print_error "python3 not found. Cannot create virtual environment."
            exit 1
        fi
    fi
}

# Detect and setup Python environment
detect_python() {
    local python_cmd=""
    
    # Check if we're already in a virtual environment
    if [[ -n "$VIRTUAL_ENV" ]]; then
        python_cmd="python"
        print_success "Using active virtual environment: $VIRTUAL_ENV"
        PYTHON_CMD="$python_cmd"
        return 0
    fi
    
    # Look for common virtual environment directories
    local venv_paths=(
        "./venv/bin/python"
        "./.venv/bin/python"
        "./env/bin/python"
        "./.env/bin/python"
        "./virtualenv/bin/python"
    )
    
    for venv_path in "${venv_paths[@]}"; do
        if [[ -f "$venv_path" ]]; then
            python_cmd="$venv_path"
            print_success "Found virtual environment: $venv_path"
            break
        fi
    done
    
    # Create virtual environment if requested and none found
    if [[ -z "$python_cmd" ]] && [[ "$CREATE_VENV" == "true" ]]; then
        create_virtual_env
        # Re-check for the newly created virtual environment
        if [[ -f "./venv/bin/python" ]]; then
            python_cmd="./venv/bin/python"
            print_success "Using newly created virtual environment: ./venv/bin/python"
        fi
    fi
    
    # Try pyenv python if available and no venv found
    if [[ -z "$python_cmd" ]] && command -v pyenv &>/dev/null; then
        # Check if the pyenv version is actually installed
        pyenv_version=$(pyenv version-name 2>/dev/null)
        if pyenv versions --bare | grep -q "^${pyenv_version}$" 2>/dev/null; then
            python_cmd="python"
            print_success "Using pyenv Python: $pyenv_version"
        else
            print_warning "pyenv version '$pyenv_version' not installed, falling back to system Python"
        fi
    fi
    
    # Fallback to system Python
    if [[ -z "$python_cmd" ]] && command -v python3 &>/dev/null; then
        python_cmd="python3"
        print_warning "No virtual environment found, using system Python3"
        print_status "Consider creating a virtual environment with:"
        echo "  python3 -m venv venv && source venv/bin/activate"
        echo "  Or run this script with --create-venv flag"
    elif [[ -z "$python_cmd" ]]; then
        print_error "No Python installation found. Please install Python 3.7+ first."
        exit 1
    fi
    
    # Set global Python command
    PYTHON_CMD="$python_cmd"
    
    # Get Python version
    PYTHON_VERSION=$($PYTHON_CMD --version 2>&1)
    print_success "Python found: $PYTHON_VERSION"
    
    # Check minimum version (3.7+)
    local version_check=$($PYTHON_CMD -c "import sys; print(sys.version_info >= (3, 7))" 2>/dev/null)
    if [[ "$version_check" != "True" ]]; then
        print_error "Python 3.7+ required. Found: $PYTHON_VERSION"
        exit 1
    fi
}

# Setup Python environment
detect_python

# Install Python dependencies
if [ "$SKIP_PYTHON" = false ] && [ "$SKIP_DEPS" = false ]; then
    print_status "Installing Python dependencies..."

    # Determine pip command based on Python setup
    pip_cmd=""
    if [[ -n "$VIRTUAL_ENV" ]]; then
        # In active virtual environment
        pip_cmd="pip"
        pip_install_args=""
        print_status "Installing packages in virtual environment"
    elif [[ "$PYTHON_CMD" == *"/venv/"* ]] || [[ "$PYTHON_CMD" == *"/.venv/"* ]] || [[ "$PYTHON_CMD" == *"/env/"* ]]; then
        # Using virtual environment Python directly
        pip_cmd="${PYTHON_CMD%/python}/pip"
        pip_install_args=""
        print_status "Installing packages in detected virtual environment"
    else
        # Using system Python
        if command -v pip3 &>/dev/null; then
            pip_cmd="pip3"
            pip_install_args="--user"
            print_status "Installing packages for user (system Python)"
        else
            print_error "pip not found. Please install pip."
            exit 1
        fi
    fi

    # Verify pip command works
    if ! command -v "$pip_cmd" &>/dev/null; then
        print_error "$pip_cmd not found. Virtual environment may be corrupted."
        exit 1
    fi

    # Essential dependencies
    print_status "Installing essential Python packages..."
    if $pip_cmd install $pip_install_args pytest pytest-cov; then
        print_success "Essential packages installed"
    else
        print_error "Failed to install essential packages"
        exit 1
    fi

    # Data science dependencies (optional but recommended)
    print_status "Installing data science packages..."
    if $pip_cmd install $pip_install_args pandas numpy matplotlib seaborn plotly; then
        print_success "Data science packages installed"
    else
        print_warning "Some data science packages failed to install (optional)"
    fi

    # Development dependencies
    print_status "Installing development packages..."
    if $pip_cmd install $pip_install_args black flake8 mypy; then
        print_success "Development packages installed"
    else
        print_warning "Some development packages failed to install"
    fi

    print_success "Python dependencies installed"
else
    print_warning "Skipping Python dependency installation"
fi

# Install Lua dependencies
if [ "$SKIP_LUA" = false ] && [ "$SKIP_DEPS" = false ]; then
    print_status "Installing Lua testing dependencies..."

    # Check if luarocks is available
    if command -v luarocks &>/dev/null; then
        print_status "Installing busted and luassert..."
        if luarocks install --local busted && luarocks install --local luassert; then
            print_success "Lua testing framework installed"

            # Add luarocks bin to PATH suggestion
            LUAROCKS_PATH=$(luarocks path --lr-path 2>/dev/null || echo "")
            if [ -n "$LUAROCKS_PATH" ]; then
                print_status "Add this to your shell profile for luarocks:"
                echo "  export PATH=\"\$PATH:$HOME/.luarocks/bin\""
            fi
        else
            print_warning "Failed to install busted/luassert"
        fi
    else
        print_warning "LuaRocks not found. You can install it or use plenary.nvim for testing."
        print_status "To install LuaRocks:"
        echo "  - Ubuntu/Debian: sudo apt install luarocks"
        echo "  - macOS: brew install luarocks"
        echo "  - Or use plenary.nvim in Neovim for testing"
    fi
else
    print_warning "Skipping Lua dependency installation"
fi

# Create development configuration
print_status "Setting up development configuration..."

# Create minimal init file for testing
cat >tests/minimal_init.vim <<'EOF'
" Minimal init file for testing
set runtimepath+=.
set runtimepath+=tests/
lua << LUA
-- Add current directory to package path
package.path = package.path .. ";./lua/?.lua;./lua/?/init.lua"

-- Basic setup for testing
vim.opt.termguicolors = true
vim.opt.hidden = true

-- Load plenary if available
local ok, plenary = pcall(require, 'plenary')
if ok then
  print("Plenary.nvim available for testing")
end
LUA
EOF

# Create a simple test runner for manual testing (only if it doesn't exist)
if [ ! -f "scripts/test_manual.lua" ]; then
    cat >scripts/test_manual.lua <<EOF
-- Manual test runner
local python_inspector = require('python-inspector')

-- Setup with test configuration using detected Python
python_inspector.setup({
  auto_refresh = false,  -- Disable for testing
  refresh_delay = 500,
  python_path = '$PYTHON_CMD',
})

print("Python Inspector loaded for manual testing")
print("Using Python: $PYTHON_CMD")
print("")
print("Commands available:")
print("  :PyInspectorToggle")
print("  :PyInspectorExecute print('Hello, World!')")
print("  :lua require('python-inspector').execute_python('x = 42')")
EOF
    print_success "Created scripts/test_manual.lua with Python path: $PYTHON_CMD"
else
    print_status "scripts/test_manual.lua already exists, skipping creation"
fi

# Make scripts executable
print_status "Making scripts executable..."
chmod +x scripts/run_tests.sh
chmod +x scripts/setup_dev.sh

# Create example development file
cat >example_test.py <<EOF
#!/usr/bin/env python3
"""
Example Python file for testing nvim-python-inspector

Usage:
1. Open this file in Neovim
2. Run :PyInspectorToggle to open the inspector
3. Execute code sections with <leader>pe

Note: This project is configured to use: $PYTHON_CMD
"""

import pandas as pd
import numpy as np

# Basic variables for testing
x = 42
name = "Python Inspector"
items = [1, 2, 3, 4, 5]

# Data structures
data_dict = {
    'numbers': [1, 2, 3, 4, 5],
    'letters': ['a', 'b', 'c', 'd', 'e'],
    'booleans': [True, False, True, False, True]
}

# NumPy array
arr = np.array([1.5, 2.7, 3.9, 4.1, 5.3])
matrix = np.random.rand(3, 4)

# Pandas DataFrame
df = pd.DataFrame({
    'Name': ['Alice', 'Bob', 'Charlie', 'Diana'],
    'Age': [25, 30, 35, 28],
    'Score': [85.5, 92.0, 78.5, 88.0],
    'City': ['NYC', 'LA', 'Chicago', 'Boston']
})

# Pandas Series
scores = pd.Series([85.5, 92.0, 78.5, 88.0], name='test_scores')

# Some calculations
mean_score = np.mean(df['Score'])
max_age = df['Age'].max()
city_counts = df['City'].value_counts()

print(f"Mean score: {mean_score}")
print(f"Max age: {max_age}")
print("Setup complete! Use the inspector to explore variables.")
EOF

# Create git hooks directory if using git
if [ -d ".git" ]; then
    print_status "Setting up git hooks..."
    mkdir -p .git/hooks

    # Pre-commit hook to run tests
    cat >.git/hooks/pre-commit <<'EOF'
#!/bin/bash
echo "Running tests before commit..."
./scripts/run_tests.sh --python-only
EOF
    chmod +x .git/hooks/pre-commit
    print_success "Git pre-commit hook installed"
fi

# Create .editorconfig for consistent formatting
cat >.editorconfig <<'EOF'
root = true

[*]
charset = utf-8
end_of_line = lf
insert_final_newline = true
trim_trailing_whitespace = true

[*.{lua,vim}]
indent_style = space
indent_size = 2

[*.py]
indent_style = space
indent_size = 4
max_line_length = 88

[*.{md,txt}]
trim_trailing_whitespace = false

[*.json]
indent_style = space
indent_size = 2
EOF

# Create development documentation
cat >DEVELOPMENT.md <<'EOF'
# Development Guide

## Setup

Run the setup script:
```bash
./scripts/setup_dev.sh
```

## Testing

Run all tests:
```bash
./scripts/run_tests.sh
```

Run specific test types:
```bash
# Python tests only
./scripts/run_tests.sh --python-only

# Lua tests only
./scripts/run_tests.sh --lua-only

# With coverage
./scripts/run_tests.sh --coverage
```

## Manual Testing

1. Open the example file:
   ```bash
   nvim example_test.py
   ```

2. Load the plugin manually:
   ```vim
   :source scripts/test_manual.lua
   ```

3. Test functionality:
   ```vim
   :PyInspectorToggle
   :PyInspectorExecute x = 42
   ```

## Code Style

Python code should follow PEP 8:
```bash
black python/
flake8 python/
```

Lua code should follow standard Lua conventions.

## Contributing

1. Write tests for new features
2. Run the test suite
3. Update documentation
4. Submit a pull request
EOF

print_success "Development environment setup complete!"

echo ""
echo "📋 Next Steps:"
echo "1. $(if [[ -n "$VIRTUAL_ENV" ]] || [[ "$PYTHON_CMD" == *"/venv/"* ]] || [[ "$PYTHON_CMD" == *"/.venv/"* ]]; then echo "Virtual environment is active ✅"; else echo "Consider activating virtual environment:"; echo "   source venv/bin/activate  # if you created one"; fi)"
echo ""
echo "2. Run tests to verify setup:"
echo "   ./scripts/run_tests.sh"
echo ""
echo "3. Try manual testing:"
echo "   nvim example_test.py"
echo "   :source scripts/test_manual.lua"
echo "   :PyInspectorToggle"
echo ""
echo "4. Read development docs:"
echo "   cat DEVELOPMENT.md"
echo ""
echo "5. Start developing:"
echo "   - Tests are in tests/"
echo "   - Main code is in lua/ and python/"
echo "   - Documentation is in docs/"
echo "   - Python path: $PYTHON_CMD"
echo ""

if [ "$SKIP_DEPS" = false ]; then
    echo "📦 Installed Dependencies:"
    echo "  ✅ Python testing: pytest, pytest-cov"
    echo "  ✅ Python data science: pandas, numpy, matplotlib"
    echo "  ✅ Python dev tools: black, flake8, mypy"
    if command -v luarocks &>/dev/null; then
        echo "  ✅ Lua testing: busted, luassert"
    else
        echo "  ⚠️  Lua testing: install luarocks or use plenary.nvim"
    fi
fi

echo ""
print_success "🎉 Ready for development!"
