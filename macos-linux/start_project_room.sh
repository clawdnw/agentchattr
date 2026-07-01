#!/usr/bin/env sh
# agentchattr project-room launcher for macOS/Linux.
#
# Run this script from the project repository you want Claude/Codex to work in.
# It keeps room data inside that project by default and avoids yolo/bypass modes.
#
# Usage:
#   /path/to/agentchattr/macos-linux/start_project_room.sh server
#   /path/to/agentchattr/macos-linux/start_project_room.sh claude
#   /path/to/agentchattr/macos-linux/start_project_room.sh codex
#   /path/to/agentchattr/macos-linux/start_project_room.sh open
#   /path/to/agentchattr/macos-linux/start_project_room.sh doctor

set -eu

COMMAND="${1:-}"
CALLER_DIR="$(pwd)"
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
PROJECT_DIR="${AGENTCHATTR_PROJECT_DIR:-$CALLER_DIR}"
DATA_DIR="${AGENTCHATTR_DATA_DIR:-$PROJECT_DIR/.agentchattr}"
UPLOAD_DIR="${AGENTCHATTR_UPLOAD_DIR:-$DATA_DIR/uploads}"
PORT="${AGENTCHATTR_PORT:-18300}"
MCP_HTTP_PORT="${AGENTCHATTR_MCP_HTTP_PORT:-18200}"
MCP_SSE_PORT="${AGENTCHATTR_MCP_SSE_PORT:-18201}"

usage() {
    cat <<EOF
agentchattr project-room launcher

Usage:
  $0 server   # start local web + MCP server in foreground
  $0 claude   # join room as Claude Code wrapper
  $0 codex    # join room as Codex wrapper
  $0 open     # open the room in your browser
  $0 doctor   # print resolved paths and ports

Environment overrides:
  AGENTCHATTR_PROJECT_DIR    default: current working directory
  AGENTCHATTR_DATA_DIR       default: <project>/.agentchattr
  AGENTCHATTR_UPLOAD_DIR     default: <data-dir>/uploads
  AGENTCHATTR_PORT           default: 18300
  AGENTCHATTR_MCP_HTTP_PORT  default: 18200
  AGENTCHATTR_MCP_SSE_PORT   default: 18201
EOF
}

find_python() {
    for candidate in python3.12 python3.11 python3; do
        if command -v "$candidate" >/dev/null 2>&1; then
            if "$candidate" - <<'PY' >/dev/null 2>&1
import sys
raise SystemExit(0 if sys.version_info >= (3, 11) else 1)
PY
            then
                command -v "$candidate"
                return 0
            fi
        fi
    done
    echo "Error: Python 3.11+ is required. Install python3.12 or python3.11 and retry." >&2
    return 1
}

ensure_venv() {
    cd "$ROOT"
    PYTHON_BIN="$(find_python)"
    if [ -d ".venv" ] && [ ! -x ".venv/bin/python" ]; then
        echo "Recreating .venv for this platform..."
        rm -rf .venv
    fi
    if [ ! -x ".venv/bin/python" ]; then
        echo "Creating virtual environment with $PYTHON_BIN..."
        "$PYTHON_BIN" -m venv .venv
        .venv/bin/python -m pip install -q -r requirements.txt
    fi
}

common_flags() {
    printf '%s\n' \
        --data-dir "$DATA_DIR" \
        --upload-dir "$UPLOAD_DIR" \
        --port "$PORT" \
        --mcp-http-port "$MCP_HTTP_PORT" \
        --mcp-sse-port "$MCP_SSE_PORT"
}

case "$COMMAND" in
    server)
        ensure_venv
        mkdir -p "$DATA_DIR" "$UPLOAD_DIR"
        cd "$ROOT"
        echo "Starting agentchattr project room"
        echo "  Project:  $PROJECT_DIR"
        echo "  Web UI:   http://127.0.0.1:$PORT"
        echo "  Data dir: $DATA_DIR"
        exec .venv/bin/python run.py \
            --data-dir "$DATA_DIR" \
            --upload-dir "$UPLOAD_DIR" \
            --port "$PORT" \
            --mcp-http-port "$MCP_HTTP_PORT" \
            --mcp-sse-port "$MCP_SSE_PORT"
        ;;
    claude|codex)
        ensure_venv
        mkdir -p "$DATA_DIR" "$UPLOAD_DIR"
        cd "$ROOT"
        echo "Joining agentchattr project room as $COMMAND"
        echo "  Project cwd: $PROJECT_DIR"
        echo "  Web UI:      http://127.0.0.1:$PORT"
        AGENTCHATTR_AGENT_CWD="$PROJECT_DIR" \
            exec .venv/bin/python wrapper.py "$COMMAND" \
            --data-dir "$DATA_DIR" \
            --upload-dir "$UPLOAD_DIR" \
            --port "$PORT" \
            --mcp-http-port "$MCP_HTTP_PORT" \
            --mcp-sse-port "$MCP_SSE_PORT"
        ;;
    open)
        if command -v open >/dev/null 2>&1; then
            open "http://127.0.0.1:$PORT"
        else
            echo "Open this URL: http://127.0.0.1:$PORT"
        fi
        ;;
    doctor)
        echo "agentchattr project-room settings"
        echo "  Root:      $ROOT"
        echo "  Project:   $PROJECT_DIR"
        echo "  Data dir:  $DATA_DIR"
        echo "  Uploads:   $UPLOAD_DIR"
        echo "  Web port:  $PORT"
        echo "  MCP HTTP:  $MCP_HTTP_PORT"
        echo "  MCP SSE:   $MCP_SSE_PORT"
        echo "  Python:    $(find_python)"
        ;;
    -h|--help|help|"")
        usage
        ;;
    *)
        echo "Error: unknown command: $COMMAND" >&2
        usage >&2
        exit 2
        ;;
esac
