#!/usr/bin/env bash
# Run from outside an activated venv. Optional argument is an existing torch Python.
set -euo pipefail
unset LD_LIBRARY_PATH CC CXX VIRTUAL_ENV CUDA_HOME ROCM_HOME
export PYTHONDONTWRITEBYTECODE=1
for interpreter in python python3; do
  "$interpreter" -c 'import sys, os; assert sys.version_info[:2] == (3, 12); print(sys.executable, os.environ["CC"])'
done
uv --version
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
cd "$work"
uv venv --python 3.12.9
uv pip install --only-binary=:all: numpy==2.2.6
uv run --no-project --python "$work/.venv/bin/python" python - <<'PY'
import ctypes, os, subprocess, sysconfig
from pathlib import Path
import numpy as np
assert np.arange(4).sum() == 6
print("NumPy", np.__version__)
Path("probe.c").write_text("""
#include <Python.h>
static struct PyModuleDef mod = {PyModuleDef_HEAD_INIT, "probe", NULL, -1, NULL};
PyMODINIT_FUNC PyInit_probe(void) { return PyModule_Create(&mod); }
""")
subprocess.run([os.environ["CC"], "-shared", "-fPIC", "-I"+sysconfig.get_path("include"),
                "probe.c", "-o", "probe.so"], check=True)
import probe
print("Native extension imported")
if "CUDA_HOME" in os.environ:
    root = Path(os.environ["CUDA_HOME"])
    assert (root / "include/cuda_runtime.h").exists()
    subprocess.run([root / "bin/nvcc", "--version"], check=True)
    assert ctypes.CDLL("libcuda.so.1").cuInit(0) == 0
    Path("kernel.cu").write_text("__global__ void test() {} int main() { return 0; }")
    subprocess.run([root / "bin/nvcc", "-arch=sm_120", "kernel.cu", "-o", "kernel"], check=True)
else:
    assert ctypes.CDLL("libamdhip64.so").hipInit(0) == 0
print("Driver initialized")
PY
if [[ $# -gt 0 ]]; then
  "$1" -B -c 'import torch; assert torch.cuda.is_available(); print("Direct venv GPU available")'
  uv run --no-project --python "$work/.venv/bin/python" -- "$1" -B - <<'PY'
import os, torch
assert torch.version.cuda if "CUDA_HOME" in os.environ else torch.version.hip
x = torch.ones((64, 64), device="cuda")
assert (x @ x).cpu().eq(64).all().item()
print(torch.__version__, torch.cuda.get_device_name(), "matrix product OK")
PY
fi
