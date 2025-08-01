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
