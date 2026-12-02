#!/usr/bin/env bash
set -Eeuo pipefail

# Local-only launcher for the AI Document Platform. Does not touch the VPS,
# Git, PostgreSQL configuration, or deployment workflows.

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
BACKEND="$ROOT/backend"
FRONTEND="$ROOT/frontend"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/ai-document-platform"
LOG_DIR="$STATE_DIR/logs"
PID_DIR="$STATE_DIR/pids"
BACKEND_PORT="${AI_DOCUMENT_PLATFORM_BACKEND_PORT:-8000}"
FRONTEND_PORT="${AI_DOCUMENT_PLATFORM_FRONTEND_PORT:-4173}"

mkdir -p "$LOG_DIR" "$PID_DIR"

if [[ "${1:-}" == "--stop" ]]; then
  for name in frontend backend; do
    pidfile="$PID_DIR/$name.pid"
    if [[ -f "$pidfile" ]]; then
      pid="$(cat "$pidfile")"
      kill "$pid" 2>/dev/null || true
      rm -f "$pidfile"
      printf 'Stopped %s (PID %s)
' "$name" "$pid"
    else
      printf '%s is not running
' "$name"
    fi
  done
  exit 0
fi

fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

[[ -d "$BACKEND" ]] || fail "Backend directory not found: $BACKEND"
[[ -d "$FRONTEND" ]] || fail "Frontend directory not found: $FRONTEND"
[[ -f "$BACKEND/pyproject.toml" ]] || fail "Missing backend/pyproject.toml"
[[ -f "$FRONTEND/package.json" ]] || fail "Missing frontend/package.json"
[[ -f "$BACKEND/.env" || -f "$ROOT/.env" ]] || fail "No .env found in project root or backend/.env; refusing to start without database configuration."
command -v uv >/dev/null 2>&1 || fail "uv is not installed or not on PATH"
command -v npm >/dev/null 2>&1 || fail "npm is not installed or not on PATH"
command -v curl >/dev/null 2>&1 || fail "curl is required for health checks"

port_free() {
  local port="$1"
  if command -v ss >/dev/null 2>&1; then
    ! ss -ltnH "sport = :$port" | grep -q .
  else
    ! curl -fsS --max-time 1 "http://127.0.0.1:$port/" >/dev/null 2>&1
  fi
}

start_service() {
  local name="$1"; shift
  local pidfile="$PID_DIR/$name.pid"
  local logfile="$LOG_DIR/$name.log"
  if [[ -f "$pidfile" ]] && kill -0 "$(cat "$pidfile")" 2>/dev/null; then
    printf '%s already running (PID %s)\n' "$name" "$(cat "$pidfile")"
    return 0
  fi
  rm -f "$pidfile"
  nohup "$@" >>"$logfile" 2>&1 </dev/null &
  echo "$!" > "$pidfile"
  printf '%s started (PID %s)\n' "$name" "$(cat "$pidfile")"
}

stop_service() {
  local name="$1" pidfile="$PID_DIR/$name.pid"
  if [[ -f "$pidfile" ]]; then
    local pid
    pid="$(cat "$pidfile")"
    if kill -0 "$pid" 2>/dev/null; then
      kill "$pid" 2>/dev/null || true
      for _ in {1..30}; do kill -0 "$pid" 2>/dev/null || break; sleep 0.2; done
      kill -0 "$pid" 2>/dev/null && kill -KILL "$pid" 2>/dev/null || true
    fi
    rm -f "$pidfile"
  fi
}

if ! port_free "$BACKEND_PORT"; then
  fail "Port $BACKEND_PORT is already occupied. Nothing was stopped; identify the existing listener before proceeding."
fi
if ! port_free "$FRONTEND_PORT"; then
  fail "Port $FRONTEND_PORT is already occupied. Nothing was stopped; identify the existing listener before proceeding."
fi

cleanup_on_error() {
  local status=$?
  if (( status != 0 )); then
    stop_service frontend
    stop_service backend
    printf '\nLocal startup failed. Logs:\n  %s/backend.log\n  %s/frontend.log\n' "$LOG_DIR" "$LOG_DIR" >&2
  printf '\n--- backend log (last 50 lines) ---\n' >&2
  tail -n 50 "$LOG_DIR/backend.log" 2>/dev/null >&2 || true
  printf '\n--- frontend log (last 50 lines) ---\n' >&2
  tail -n 50 "$LOG_DIR/frontend.log" 2>/dev/null >&2 || true
  exit "$status"
  fi
}
trap cleanup_on_error EXIT

printf 'Installing backend dependencies from uv.lock...\n'
(cd "$BACKEND" && uv sync --locked)
printf 'Installing frontend dependencies...\n'
(cd "$FRONTEND" && npm ci)
printf 'Building production frontend...\n'
(cd "$FRONTEND" && npm run build)

start_service backend bash -lc "cd '$BACKEND' && exec uv run python -m uvicorn main:app --host 127.0.0.1 --port '$BACKEND_PORT'"
start_service frontend bash -lc "cd '$FRONTEND' && exec npm run preview -- --host 127.0.0.1 --port '$FRONTEND_PORT' --strictPort"

printf 'Checking backend health'
for _ in {1..40}; do
  if curl -fsS --max-time 2 "http://127.0.0.1:$BACKEND_PORT/health" >/dev/null; then break; fi
  sleep 1
  printf '.'
done
curl -fsS --max-time 3 "http://127.0.0.1:$BACKEND_PORT/health" >/dev/null || fail "Backend /health did not become ready"
printf ' OK\n'

printf 'Checking database-backed documents endpoint...\n'
curl -fsS --max-time 10 "http://127.0.0.1:$BACKEND_PORT/documents" >/dev/null || fail "Backend /documents failed; check DATABASE_URL and backend log"

printf 'Checking frontend...\n'
curl -fsS --max-time 5 "http://127.0.0.1:$FRONTEND_PORT/" >/dev/null || fail "Frontend did not serve its page"

printf 'Checking frontend /api/documents proxy...\n'
curl -fsS --max-time 10 "http://127.0.0.1:$FRONTEND_PORT/api/documents" >/dev/null || fail "Frontend /api/documents proxy failed. The Vite preview proxy must forward /api/documents to backend /documents."

trap - EXIT
printf '\nAI Document Platform is running locally.\n'
printf '  UI:      http://127.0.0.1:%s/\n' "$FRONTEND_PORT"
printf '  API:     http://127.0.0.1:%s/\n' "$BACKEND_PORT"
printf '  Logs:    %s\n' "$LOG_DIR"
printf '  Stop:    %s/deploy-local.sh --stop\n' "$ROOT/deploy"
