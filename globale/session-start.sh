#!/bin/bash
# Hook: SessionStart v2
# Loads context at session start based on level declared in .claude/.ctx-state.
#
# Behavior per level:
#   0 → nothing (virgin session)
#   1 → local ARCHITECTURE.md + ERRORS.md
#   2 → local + parent ARCHITECTURE + ERRORS
#   3 → local ARCHITECTURE + ERRORS (areas injected by user-prompt-submit)
#   4 → local + parent ARCHITECTURE + ERRORS (all contexts injected by user-prompt-submit) (default)

INPUT=$(cat)
CWD=$(echo "$INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('cwd',''))" 2>/dev/null)
SESSION_ID=$(echo "$INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('session_id',''))" 2>/dev/null)

rm -f "${TMPDIR:-/tmp}/claude-ctx-injected-$SESSION_ID"

if [ -z "$CWD" ]; then
  exit 0
fi

CLAUDE_DIR="$CWD/.claude"
CTX_STATE="$CLAUDE_DIR/.ctx-state"
PARENT_CLAUDE_DIR="$(dirname "$CWD")/.claude"

# Set Warp tab title with project name
PROJECT=$(basename "$CWD")
printf '\e]0;Claude: %s\a' "$PROJECT" > /dev/tty 2>/dev/null

# If no .claude/ in project, just warn
if [ ! -d "$CLAUDE_DIR" ]; then
  printf "⚠️ No .claude/ found. Run /init-project to initialize the memory system."
  exit 0
fi

# Read level from state. Default 4 if missing (final level set by /ctx)
LEVEL=4
if [ -f "$CTX_STATE" ]; then
  LEVEL=$(python3 -c "
import json
try:
  with open('$CTX_STATE') as f:
    print(json.load(f).get('level', 1))
except:
  print(1)
" 2>/dev/null)
fi

# Override via env var (priority)
if [ -n "$CLAUDE_CTX_LEVEL" ]; then
  LEVEL="$CLAUDE_CTX_LEVEL"
fi

CONTEXT=""

# Level 0 → nothing
if [ "$LEVEL" = "0" ]; then
  exit 0
fi

# Local ARCHITECTURE (always except level 0)
if [ -f "$CLAUDE_DIR/ARCHITECTURE.md" ]; then
  CONTEXT="$CONTEXT## Project architecture\n$(cat "$CLAUDE_DIR/ARCHITECTURE.md")\n\n"
fi

# Parent ARCHITECTURE only for level 2 or 4
if [ "$LEVEL" = "2" ] || [ "$LEVEL" = "4" ]; then
  if [ -f "$PARENT_CLAUDE_DIR/ARCHITECTURE.md" ]; then
    CONTEXT="$CONTEXT## Monorepo architecture (parent)\n$(cat "$PARENT_CLAUDE_DIR/ARCHITECTURE.md")\n\n"
  fi
fi

# ERRORS.md always if exists (it's brief and valuable)
if [ -f "$CLAUDE_DIR/ERRORS.md" ]; then
  CONTEXT="$CONTEXT## Errors NOT to repeat\n$(cat "$CLAUDE_DIR/ERRORS.md")\n\n"
fi

# Show current level to Claude
CONTEXT="$CONTEXT---\n📊 Active context level: **$LEVEL** (change via /ctx N)\n"

# Output to context
if [ -n "$CONTEXT" ]; then
  printf "%b" "$CONTEXT"
fi

exit 0
