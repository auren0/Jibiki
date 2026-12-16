#!/bin/sh
# Builds assets/db and assets/db_parts on a fresh clone. Run: sh tool/setup.sh
set -e
cd "$(dirname "$0")/.."
PY=python3
"$PY" -c '' 2>/dev/null || PY=python

if grep -q '^[[:space:]]*[^#[:space:]]' tool/requirements.txt; then
  "$PY" -m pip install -r tool/requirements.txt
fi
"$PY" tool/build_db.py
"$PY" tool/split_db.py
