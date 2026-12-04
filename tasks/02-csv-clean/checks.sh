#!/usr/bin/env bash
# Deterministic grading for 02-csv-clean — delegates to validator.py.
cd "$(dirname "$0")"
python3 validator.py
