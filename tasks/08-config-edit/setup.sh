#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
rm -rf work
cp -r fixtures/repo work
