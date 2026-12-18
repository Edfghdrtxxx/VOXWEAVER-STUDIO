#!/usr/bin/env bash
# VoxWeaver one-click activator (dev stack + open UI).
# Idempotent: if already running, just opens the browser.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

UI_URL="${VOXWEAVER_UI_URL:-http://localhost:5173}"
API_HEALTH="${VOXWEAVER_API_HEALTH:-http://localhost:3001/api/health}"
UI_HOST_PORT=5173
WAIT_SECS="${VOXWEAVER_WAIT_SECS:-90}"
PID_FILE="${ROOT}/.voxweaver-dev.pid"
LOG_FILE="${ROOT}/.voxweaver-dev.log"

# ── shell env (nvm / corepack / Homebrew) ──────────────────────────────────
load_node_env() {
  export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
  if [[ -s "$NVM_DIR/nvm.sh" ]]; then
    # shellcheck disable=SC1090
    . "$NVM_DIR/nvm.sh"
  fi
  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)" 2>/dev/null || true
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)" 2>/dev/null || true
  fi
  if ! command -v pnpm >/dev/null 2>&1; then
    if command -v corepack >/dev/null 2>&1; then
      corepack enable >/dev/null 2>&1 || true
      corepack prepare pnpm@11.9.0 --activate >/dev/null 2>&1 || true
    fi
  fi
}

url_ok() {
  local url="$1"
  curl -sf -o /dev/null --connect-timeout 1 --max-time 2 "$url" 2>/dev/null
}

port_listening() {
  local port="$1"
  if command -v lsof >/dev/null 2>&1; then
    lsof -nP -iTCP:"$port" -sTCP:LISTEN >/dev/null 2>&1
  else
    return 1
  fi
}

open_ui() {
  echo "Opening $UI_URL"
  if command -v open >/dev/null 2>&1; then
    open "$UI_URL"
  elif command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$UI_URL"
  else
    echo "Open this URL in your browser: $UI_URL"
  fi
}

wait_for_ui() {
  local i=0
  echo "Waiting for UI at $UI_URL (up to ${WAIT_SECS}s)…"
  while (( i < WAIT_SECS )); do
    if url_ok "$UI_URL"; then
      echo "UI is ready."
      return 0
    fi
    sleep 1
    i=$((i + 1))
  done
  echo "Timed out waiting for $UI_URL" >&2
  echo "Last log lines:" >&2
  tail -n 40 "$LOG_FILE" 2>/dev/null || true
  return 1
}

print_banner() {
  cat <<EOF

  VoxWeaver Studio — one-click activate
  ─────────────────────────────────────
  Project: $ROOT
  UI:      $UI_URL   ← use this in the browser
  API:     http://localhost:3001  (backend only; blank page is normal)
  Log:     $LOG_FILE
  Stop:    Ctrl+C  or  ./scripts/stop.sh

EOF
}

# ── main ───────────────────────────────────────────────────────────────────
load_node_env

if ! command -v pnpm >/dev/null 2>&1; then
  echo "error: pnpm not found. Install Node 18+ and enable pnpm (corepack enable)." >&2
  exit 1
fi

if ! command -v node >/dev/null 2>&1; then
  echo "error: node not found. Install Node 18+ (nvm or system package)." >&2
  exit 1
fi

print_banner

# Already running → just open the correct URL (never leave user on :3001 alone)
if url_ok "$UI_URL" || port_listening "$UI_HOST_PORT"; then
  echo "Dev UI already running."
  open_ui
  # Keep a double-clicked .command window from vanishing immediately
  if [[ -t 0 ]] && [[ "${VOXWEAVER_KEEP_OPEN:-}" == "1" ]]; then
    echo "Press Enter to close this window…"
    read -r _
  fi
  exit 0
fi

if [[ ! -d "$ROOT/node_modules" ]]; then
  echo "Installing dependencies (first run)…"
  pnpm install
fi

# Ensure shared is built before concurrent watchers (matches package.json dev)
echo "Building shared package…"
pnpm -F @voxweaver/shared build

echo "Starting dev stack (shared + server + client)…"
# Use nohup so closing an accidental parent doesn't always kill children mid-start;
# we still track the process group for stop.sh / trap.
set +e
pnpm dev >"$LOG_FILE" 2>&1 &
DEV_PID=$!
set -e
echo "$DEV_PID" >"$PID_FILE"

cleanup() {
  local code=$?
  echo ""
  echo "Stopping VoxWeaver (pid $DEV_PID)…"
  if kill -0 "$DEV_PID" 2>/dev/null; then
    # Kill process group when possible (concurrently + children)
    kill -TERM -"$DEV_PID" 2>/dev/null || kill -TERM "$DEV_PID" 2>/dev/null || true
    sleep 1
    kill -KILL -"$DEV_PID" 2>/dev/null || kill -KILL "$DEV_PID" 2>/dev/null || true
  fi
  rm -f "$PID_FILE"
  exit "$code"
}
trap cleanup INT TERM EXIT

if ! wait_for_ui; then
  exit 1
fi

# Prefer API health once UI is up (informational)
if url_ok "$API_HEALTH"; then
  echo "API health: OK ($API_HEALTH)"
else
  echo "Note: UI is up; API health not ready yet (retry in app if needed)."
fi

open_ui

echo ""
echo "Running. Leave this window open. Ctrl+C to stop."
echo "Re-run this launcher anytime — it will reopen $UI_URL if already up."
echo ""

# Tail logs in the foreground so double-click users see activity
tail -n 20 -f "$LOG_FILE" &
TAIL_PID=$!
wait "$DEV_PID"
kill "$TAIL_PID" 2>/dev/null || true
