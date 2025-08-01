#!/usr/bin/env python3
"""
Python Inspector Backend
Handles execution and introspection for the Neovim Python Inspector plugin
"""

import inspect
import io
import json
import sys
import traceback
from contextlib import redirect_stderr, redirect_stdout
from typing import Any, Dict, List, Optional

# Try to import common data science libraries
try:
    import pandas as pd

    HAS_PANDAS = True
except ImportError:
    HAS_PANDAS = False

try:
    import numpy as np

    HAS_NUMPY = True
except ImportError:
    HAS_NUMPY = False

try:
    import matplotlib.pyplot as plt

    HAS_MATPLOTLIB = True
except ImportError:
    HAS_MATPLOTLIB = False


class InspectorBackend:
    def __init__(self):
        self.namespace = {
            "__builtins__": __builtins__,
            "__name__": "__main__",
            "__doc__": None,
        }

        # Add commonly used imports to namespace
        self._setup_common_imports()

        # Track execution history
        self.execution_history = []

    def _setup_common_imports(self):
        """Add common imports to the namespace"""
        if HAS_PANDAS:
            self.namespace["pd"] = pd

        if HAS_NUMPY:
            self.namespace["np"] = np

        if HAS_MATPLOTLIB:
            self.namespace["plt"] = plt

    def execute_code(self, code: str) -> Dict[str, Any]:
        """Execute Python code and capture output"""
        stdout_capture = io.StringIO()
        stderr_capture = io.StringIO()

        try:
            with redirect_stdout(stdout_capture), redirect_stderr(stderr_capture):
                # Compile the code first to check for syntax errors
                compiled_code = compile(code, "<nvim-inspector>", "exec")

                # Execute the compiled code
                exec(compiled_code, self.namespace)

            # Capture any output
            stdout_output = stdout_capture.getvalue()
            stderr_output = stderr_capture.getvalue()

            # Add to execution history
            self.execution_history.append(
                {
                    "code": code,
                    "status": "success",
                    "stdout": stdout_output,
                    "stderr": stderr_output,
                }
            )

            result = {
                "status": "success",
                "stdout": stdout_output,
                "stderr": stderr_output,
            }

            return result

        except Exception as e:
            error_msg = traceback.format_exc()

            # Add to execution history
            self.execution_history.append(
                {"code": code, "status": "error", "error": error_msg}
            )

            return {"status": "error", "message": str(e), "traceback": error_msg}

    def get_variables(self) -> Dict[str, Dict[str, Any]]:
        """Get current variables with metadata"""
        variables = {}

        for name, obj in self.namespace.items():
            # Skip private variables and builtins
            if name.startswith("_") or name in ["pd", "np", "plt"]:
                continue

            # Skip functions, classes, and modules unless they're user-defined
            if (callable(obj) and not inspect.isfunction(obj)) or inspect.ismodule(obj):
                continue

            try:
                var_info = self._get_object_info(name, obj)
                if var_info:
                    variables[name] = var_info
            except Exception:
                # Skip variables that can't be introspected
                continue

        return variables

    def _get_object_info(self, name: str, obj: Any) -> Optional[Dict[str, Any]]:
        """Extract comprehensive information about an object"""
        try:
            info = {
                "name": name,
                "type": type(obj).__name__,
                "module": getattr(type(obj), "__module__", "builtins"),
            }

            # Get string representation (truncated)
            try:
                repr_str = repr(obj)
                info["repr"] = (
                    repr_str[:200] + "..." if len(repr_str) > 200 else repr_str
                )
            except Exception:
                info["repr"] = f"<{type(obj).__name__} object>"

            # Size information
            try:
                if hasattr(obj, "__len__"):
                    info["length"] = len(obj)
            except Exception:
                pass

            # Pandas DataFrame specific info
            if HAS_PANDAS and isinstance(obj, pd.DataFrame):
                info.update(
                    {
                        "shape": list(obj.shape),
                        "columns": list(obj.columns),
                        "dtypes": {
                            col: str(dtype) for col, dtype in obj.dtypes.items()
                        },
                        "memory_usage": obj.memory_usage(deep=True).sum(),
                        "has_nulls": obj.isnull().any().any(),
                        "index_name": obj.index.name,
                    }
                )

                # Sample data (first few rows)
                try:
                    sample_data = obj.head(3).to_dict("records")
                    info["sample"] = sample_data
                except Exception:
                    pass

            # Pandas Series specific info
            elif HAS_PANDAS and isinstance(obj, pd.Series):
                info.update(
                    {
                        "shape": [len(obj)],
                        "dtype": str(obj.dtype),
                        "has_nulls": obj.isnull().any(),
                        "unique_count": obj.nunique(),
                    }
                )

                try:
                    info["sample"] = obj.head(5).tolist()
                except Exception:
                    pass

            # NumPy array specific info
            elif HAS_NUMPY and isinstance(obj, np.ndarray):
                info.update(
                    {
                        "shape": list(obj.shape),
                        "dtype": str(obj.dtype),
                        "size": obj.size,
                        "ndim": obj.ndim,
                        "memory_usage": obj.nbytes,
                    }
                )

                # Statistical info for numeric arrays
                if np.issubdtype(obj.dtype, np.number) and obj.size > 0:
                    try:
                        info["stats"] = {
                            "min": float(np.min(obj)),
                            "max": float(np.max(obj)),
                            "mean": float(np.mean(obj)),
                            "std": float(np.std(obj)),
                        }
                    except Exception:
                        pass

            # List/tuple specific info
            elif isinstance(obj, (list, tuple)):
                info["element_types"] = list(
                    set(type(item).__name__ for item in obj[:10])
                )
                if len(obj) <= 10:
                    info["elements"] = list(obj)
                else:
                    info["sample_elements"] = list(obj[:5]) + ["..."] + list(obj[-2:])

            # Dictionary specific info
            elif isinstance(obj, dict):
                info["key_count"] = len(obj)
                if len(obj) <= 10:
                    info["keys"] = list(obj.keys())
                else:
                    keys = list(obj.keys())
                    info["sample_keys"] = keys[:5] + ["..."] + keys[-2:]

                # Type information for values
                value_types = set(type(v).__name__ for v in list(obj.values())[:10])
                info["value_types"] = list(value_types)

            # String specific info
            elif isinstance(obj, str):
                info.update(
                    {
                        "length": len(obj),
                        "lines": obj.count("\n") + 1 if obj else 1,
                    }
                )

            # Numeric types
            elif isinstance(obj, (int, float, complex)):
                info["value"] = obj

            return info

        except Exception as e:
            # Return basic info if detailed introspection fails
            return {
                "name": name,
                "type": type(obj).__name__,
                "repr": str(e),
                "error": "Failed to introspect",
            }

    def get_variable_detail(self, var_name: str) -> Optional[Dict[str, Any]]:
        """Get detailed information about a specific variable"""
        if var_name not in self.namespace:
            return None

        obj = self.namespace[var_name]
        detailed_info = self._get_object_info(var_name, obj)

        # Add additional detailed information
        if detailed_info:
            # Add methods and attributes for objects
            try:
                attrs = [attr for attr in dir(obj) if not attr.startswith("_")]
                detailed_info["attributes"] = attrs[:20]  # Limit to first 20
            except Exception:
                pass

            # For DataFrames, add more statistical info
            if HAS_PANDAS and isinstance(obj, pd.DataFrame):
                try:
                    desc = obj.describe(include="all").to_dict()
                    detailed_info["description"] = desc
                except Exception:
                    pass

        return detailed_info

    def clear_namespace(self):
        """Clear user-defined variables from namespace"""
        to_remove = []
        for name in self.namespace:
            if not name.startswith("_") and name not in ["pd", "np", "plt"]:
                to_remove.append(name)

        for name in to_remove:
            del self.namespace[name]

        return {"status": "success", "cleared": to_remove}


def main():
    """Main communication loop with Neovim"""
    backend = InspectorBackend()

    # Send ready signal
    print(json.dumps({"status": "ready"}), flush=True)

    try:
        for line in sys.stdin:
            line = line.strip()
            if not line:
                continue

            try:
                request = json.loads(line)
                action = request.get("action")
                request_id = request.get("id")

                response = {"id": request_id}

                if action == "execute":
                    code = request.get("code", "")
                    result = backend.execute_code(code)
                    response.update(result)

                elif action == "get_variables":
                    variables = backend.get_variables()
                    response["variables"] = variables
                    response["status"] = "success"

                elif action == "get_variable_detail":
                    var_name = request.get("variable")
                    detail = backend.get_variable_detail(var_name)
                    response["detail"] = detail
                    response["status"] = "success"

                elif action == "clear":
                    result = backend.clear_namespace()
                    response.update(result)

                else:
                    response["status"] = "error"
                    response["message"] = f"Unknown action: {action}"

                print(json.dumps(response), flush=True)

            except json.JSONDecodeError as e:
                error_response = {"status": "error", "message": f"Invalid JSON: {e}"}
                print(json.dumps(error_response), flush=True)

            except Exception as e:
                error_response = {
                    "status": "error",
                    "message": f"Internal error: {e}",
                    "traceback": traceback.format_exc(),
                }
                print(json.dumps(error_response), flush=True)

    except KeyboardInterrupt:
        pass
    except Exception as e:
        error_response = {"status": "error", "message": f"Fatal error: {e}"}
        print(json.dumps(error_response), flush=True)


if __name__ == "__main__":
    main()
