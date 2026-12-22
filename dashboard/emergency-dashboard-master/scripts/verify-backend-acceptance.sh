#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

for required in server.js database.js; do
  if [[ ! -f "$required" ]]; then
    echo "NO-GO: falta $required; el backend ejecutable del ZIP aún no fue incorporado a esta rama." >&2
    exit 2
  fi
done

node --check server.js
node --check database.js
node --test tests/*.test.js
python3 tests/evidence_limits_concurrency_sqlite_test.py

echo "PASS: pruebas estáticas/aisladas. La integración Node+sqlite3, HTTP, Socket.IO y Firebase staging requiere el job de integración con dependencias instaladas."
