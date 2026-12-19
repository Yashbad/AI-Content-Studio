#!/usr/bin/env bash
set -euo pipefail

python -m uvicorn server.main:app --host 127.0.0.1 --port 8008 --workers 1 &
BACKEND_PID=$!

cd /app/web-runtime
PORT="${PORT:-10000}" HOSTNAME="0.0.0.0" node server.js &
FRONTEND_PID=$!

cleanup() {
  kill "$FRONTEND_PID" "$BACKEND_PID" 2>/dev/null || true
  wait "$FRONTEND_PID" "$BACKEND_PID" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

while kill -0 "$BACKEND_PID" 2>/dev/null && kill -0 "$FRONTEND_PID" 2>/dev/null; do
  sleep 2
done
exit 1
