#!/usr/bin/python3
"""Bazel-generated entry point; arguments are stored as JSON, without a shell."""

import os
from pathlib import Path
import sys

root = Path(os.environ["TEST_SRCDIR"]) / os.environ["TEST_WORKSPACE"]
os.execv(sys.executable, [sys.executable, str(root / @LAUNCHER@),
                         str(root / @CONFIG@), *sys.argv[1:]])
