#!/bin/bash

set -e

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
LOG_DIR="$SCRIPT_DIR/automation-logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/automation-$(date +%Y%m%d_%H%M%S).log"

count_remaining_tasks() {
  if [ -f "$SCRIPT_DIR/task.json" ]; then
    grep -c '"passes": false' "$SCRIPT_DIR/task.json" 2>/dev/null || echo "0"
  else
    echo "0"
  fi
}

if [ -z "$1" ]; then
  echo "Usage: $0 <number_of_runs>"
  exit 1
fi

if ! [[ "$1" =~ ^[0-9]+$ ]]; then
  echo "Error: Argument must be a positive integer"
  exit 1
fi

TOTAL_RUNS=$1
INITIAL_TASKS=$(count_remaining_tasks)

echo "Automation log: $LOG_FILE"
echo "Tasks remaining at start: $INITIAL_TASKS"

for ((run=1; run<=TOTAL_RUNS; run++)); do
  REMAINING=$(count_remaining_tasks)

  if [ "$REMAINING" -eq 0 ]; then
    echo "All tasks completed."
    exit 0
  fi

  echo "Run $run / $TOTAL_RUNS"
  RUN_LOG="$LOG_DIR/run-${run}-$(date +%Y%m%d_%H%M%S).log"
  PROMPT_FILE=$(mktemp)

  cat > "$PROMPT_FILE" << 'PROMPT_EOF'
Please follow the workflow in CLAUDE.md:
1. Read template.config.json
2. Run ./init.sh
3. Read task.json and select the next task with passes: false
4. Implement the task in the configured project directory
5. Run the configured verification commands when applicable
6. Update progress.txt
7. Mark the task complete only after validation passes

Complete only one task in this session.
Stop if you encounter a blocking issue that requires human help.
PROMPT_EOF

  if (cd "$SCRIPT_DIR" && claude -p \
    --dangerously-skip-permissions \
    --allowed-tools "Bash Edit Read Write Glob Grep Task WebSearch WebFetch mcp__playwright__*" \
    < "$PROMPT_FILE") 2>&1 | tee "$RUN_LOG"; then
    echo "Run $run completed"
  else
    echo "Run $run finished with a non-zero exit code"
  fi

  rm -f "$PROMPT_FILE"
done

echo "Automation finished."
