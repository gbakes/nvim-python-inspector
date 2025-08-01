# Sample Python code for testing
import numpy as np
import pandas as pd

# Basic variables
x = 42
y = "hello world"
z = [1, 2, 3, 4, 5]
data_dict = {"a": 1, "b": 2, "c": 3}

# NumPy array
arr = np.array([1.5, 2.7, 3.9, 4.1, 5.3])
matrix = np.array([[1, 2], [3, 4], [5, 6]])

# Pandas DataFrame
df = pd.DataFrame(
    {
        "Name": ["Alice", "Bob", "Charlie"],
        "Age": [25, 30, 35],
        "Score": [85.5, 92.0, 78.5],
    }
)

# Pandas Series
scores = pd.Series([85.5, 92.0, 78.5, 88.0], name="test_scores")


# Function
def test_function(x, y):
    return x + y


# Class
class TestClass:
    def __init__(self, value):
        self.value = value

    def get_value(self):
        return self.value


instance = TestClass(42)
