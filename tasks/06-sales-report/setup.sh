#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
rm -rf work
mkdir -p work
cp -r fixtures/data work/data
