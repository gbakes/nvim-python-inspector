#!/usr/bin/env python3
"""
Example Python file for testing nvim-python-inspector

Usage:
1. Open this file in Neovim
2. Run :PyInspectorToggle to open the inspector
3. Execute code sections with <leader>pe

Note: This project is configured to use: python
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
