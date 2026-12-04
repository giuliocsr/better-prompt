#!/usr/bin/env python3
"""Stdlib test runner: runs every test_* function in tests/test_*.py.

No pytest needed — plain asserts work. Exit code 1 on any failure.
"""
import importlib.util
import pathlib
import sys
import traceback

root = pathlib.Path(__file__).parent
ran = failed = 0

for tf in sorted((root / "tests").glob("test_*.py")):
    spec = importlib.util.spec_from_file_location(tf.stem, tf)
    mod = importlib.util.module_from_spec(spec)
    try:
        spec.loader.exec_module(mod)
    except Exception:
        print(f"IMPORT FAIL {tf.name}")
        traceback.print_exc()
        failed += 1
        continue
    for name in sorted(dir(mod)):
        if name.startswith("test_") and callable(getattr(mod, name)):
            ran += 1
            try:
                getattr(mod, name)()
                print(f"PASS {tf.name}::{name}")
            except Exception:
                failed += 1
                print(f"FAIL {tf.name}::{name}")
                traceback.print_exc()

print(f"\n{ran - failed}/{ran} tests passed")
sys.exit(1 if failed else 0)
