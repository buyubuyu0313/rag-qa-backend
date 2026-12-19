#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.." || exit 1
.venv/bin/python -m pytest
.venv/bin/python -m ruff check app tests
