import importlib.util
import json
import os
import sys
import tempfile
import unittest
from io import StringIO

# Add the python directory to path
python_dir = os.path.join(os.path.dirname(__file__), "../../python")
sys.path.insert(0, python_dir)

# Import the backend module (with hyphen in filename)
spec = importlib.util.spec_from_file_location("python_backend", os.path.join(python_dir, "python-backend.py"))
python_backend = importlib.util.module_from_spec(spec)
spec.loader.exec_module(python_backend)

InspectorBackend = python_backend.InspectorBackend


class TestInspectorBackend(unittest.TestCase):
    def setUp(self):
        self.backend = InspectorBackend()

    def test_execute_simple_code(self):
        """Test executing simple Python code"""
        result = self.backend.execute_code("x = 42")
        self.assertEqual(result["status"], "success")
        self.assertIn("x", self.backend.namespace)
        self.assertEqual(self.backend.namespace["x"], 42)

    def test_execute_invalid_code(self):
        """Test executing invalid Python code"""
        result = self.backend.execute_code("invalid syntax here!")
        self.assertEqual(result["status"], "error")
        self.assertIn("message", result)

    def test_get_variables(self):
        """Test getting variable information"""
        # Set up some test variables
        self.backend.execute_code("x = 42")
        self.backend.execute_code("y = 'hello'")
        self.backend.execute_code("z = [1, 2, 3]")

        variables = self.backend.get_variables()

        self.assertIn("x", variables)
        self.assertIn("y", variables)
        self.assertIn("z", variables)

        # Check variable info structure
        self.assertEqual(variables["x"]["type"], "int")
        self.assertEqual(variables["y"]["type"], "str")
        self.assertEqual(variables["z"]["type"], "list")

    def test_pandas_dataframe_info(self):
        """Test pandas DataFrame introspection"""
        try:
            import pandas as pd
        except ImportError:
            self.skipTest("pandas not available")

        # Create a DataFrame
        code = """
import pandas as pd
df = pd.DataFrame({'A': [1, 2, 3], 'B': [4, 5, 6]})
"""
        result = self.backend.execute_code(code)
        self.assertEqual(result["status"], "success")

        variables = self.backend.get_variables()
        self.assertIn("df", variables)

        df_info = variables["df"]
        self.assertEqual(df_info["type"], "DataFrame")
        self.assertEqual(df_info["shape"], [3, 2])
        self.assertEqual(df_info["columns"], ["A", "B"])

    def test_numpy_array_info(self):
        """Test NumPy array introspection"""
        try:
            import numpy as np
        except ImportError:
            self.skipTest("numpy not available")

        code = """
import numpy as np
arr = np.array([1, 2, 3, 4, 5])
"""
        result = self.backend.execute_code(code)
        self.assertEqual(result["status"], "success")

        variables = self.backend.get_variables()
        self.assertIn("arr", variables)

        arr_info = variables["arr"]
        self.assertEqual(arr_info["type"], "ndarray")
        self.assertEqual(arr_info["shape"], [5])
        self.assertIn("dtype", arr_info)

    def test_clear_namespace(self):
        """Test clearing user variables"""
        # Add some variables
        self.backend.execute_code("x = 1")
        self.backend.execute_code("y = 2")

        variables_before = self.backend.get_variables()
        self.assertIn("x", variables_before)
        self.assertIn("y", variables_before)

        # Clear namespace
        result = self.backend.clear_namespace()
        self.assertEqual(result["status"], "success")

        variables_after = self.backend.get_variables()
        self.assertNotIn("x", variables_after)
        self.assertNotIn("y", variables_after)

    def test_get_variable_detail(self):
        """Test getting detailed variable information"""
        self.backend.execute_code("test_list = [1, 2, 3, 4, 5]")

        detail = self.backend.get_variable_detail("test_list")

        self.assertIsNotNone(detail)
        self.assertEqual(detail["type"], "list")
        self.assertEqual(detail["length"], 5)
        self.assertIn("elements", detail)

    def test_execution_history(self):
        """Test execution history tracking"""
        self.backend.execute_code("x = 1")
        self.backend.execute_code("y = 2")

        self.assertEqual(len(self.backend.execution_history), 2)
        self.assertEqual(self.backend.execution_history[0]["code"], "x = 1")
        self.assertEqual(self.backend.execution_history[1]["code"], "y = 2")

    def test_stdout_capture(self):
        """Test capturing stdout from executed code"""
        result = self.backend.execute_code("print('Hello, World!')")

        self.assertEqual(result["status"], "success")
        self.assertEqual(result["stdout"].strip(), "Hello, World!")


if __name__ == "__main__":
    unittest.main()
