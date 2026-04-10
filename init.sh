#!/bin/bash

set -e

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
CONFIG_FILE="$SCRIPT_DIR/template.config.json"

if [ ! -f "$CONFIG_FILE" ]; then
  echo "Error: $CONFIG_FILE not found"
  exit 1
fi

read_json() {
  python - <<'PY' "$CONFIG_FILE" "$1"
import json, sys
with open(sys.argv[1], 'r', encoding='utf-8') as f:
    data = json.load(f)
value = data.get(sys.argv[2])
if isinstance(value, bool):
    print(str(value).lower())
elif value is None:
    print("")
else:
    print(value)
PY
}

PROJECT_NAME=$(read_json projectName)
PROJECT_DIR=$(read_json projectDir)
INSTALL_COMMAND=$(read_json installCommand)
DEV_COMMAND=$(read_json devCommand)
START_DEV_SERVER=$(read_json startDevServer)
DEV_SERVER_URL=$(read_json devServerUrl)

if [ -z "$PROJECT_DIR" ]; then
  echo "Error: projectDir is missing in $CONFIG_FILE"
  exit 1
fi

echo "Initializing project: ${PROJECT_NAME:-Unnamed Project}"
echo "Project directory: $PROJECT_DIR"

PROJECT_PATH="$SCRIPT_DIR/$PROJECT_DIR"

if [ ! -d "$PROJECT_PATH" ]; then
  echo "Warning: project directory '$PROJECT_DIR' does not exist yet."
  echo "This usually means the project code has not been generated yet."
  echo "Continue after Claude creates the initial project files."
  exit 0
fi

if [ -z "$(ls -A "$PROJECT_PATH")" ]; then
  echo "Warning: project directory '$PROJECT_DIR' is empty."
  echo "Generate the initial project files before installing dependencies or starting services."
  exit 0
fi

if [ -n "$INSTALL_COMMAND" ]; then
  echo "Installing dependencies..."
  (cd "$PROJECT_PATH" && eval "$INSTALL_COMMAND")
fi

if [ "$START_DEV_SERVER" = "true" ] && [ -n "$DEV_COMMAND" ]; then
  echo "Starting development server..."
  (cd "$PROJECT_PATH" && eval "$DEV_COMMAND") &
  SERVER_PID=$!
  echo "Development server started (PID: $SERVER_PID)"
  if [ -n "$DEV_SERVER_URL" ]; then
    echo "URL: $DEV_SERVER_URL"
  fi
else
  echo "No development server started."
fi

echo "Initialization complete."
