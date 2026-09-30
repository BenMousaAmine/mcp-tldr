#!/bin/bash
# Hook: UserPromptSubmit v2.2
# Reads .claude/.ctx-state to know which context level to load.
# If .ctx-state doesn't exist, level 4 is the default.
#
# Behavior per level:
#   0 → nothing
#   1 → nothing here (handled by session-start.sh)
#   2 → nothing here (handled by session-start.sh)
#   3 → inject only declared areas in .ctx-state
#   4 → inject all .claude/context/*.md available

INPUT=$(cat)
PROMPT=$(echo "$INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('prompt',''))" 2>/dev/null)
CWD=$(echo "$INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('cwd',''))" 2>/dev/null)
SESSION_ID=$(echo "$INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('session_id',''))" 2>/dev/null)

CLAUDE_DIR="$CWD/.claude"
CTX_STATE="$CLAUDE_DIR/.ctx-state"
CONTEXT_DIR="$CLAUDE_DIR/context"

# Skip if no .claude/ in project (project without system)
[ ! -d "$CLAUDE_DIR" ] && exit 0

# If user is launching /ctx, let the slash command handle it
case "$PROMPT" in
  /ctx*) exit 0 ;;
esac

LEVEL=4
AREAS=""
STAMP="default"

if [ -f "$CTX_STATE" ]; then
  LEVEL=$(python3 -c "
import json
try:
  with open('$CTX_STATE') as f:
    print(json.load(f).get('level', 1))
except:
  print(1)
" 2>/dev/null)

  AREAS=$(python3 -c "
import json
try:
  with open('$CTX_STATE') as f:
    areas = json.load(f).get('areas', [])
    print(' '.join(areas))
except:
  print('')
" 2>/dev/null)

  STAMP=$(python3 -c "
import json
try:
  with open('$CTX_STATE') as f:
    print(json.load(f).get('lastUpdate', ''))
except:
  print('')
" 2>/dev/null)
fi

# Levels 0, 1, 2 → nothing to inject here (handled by session-start.sh)
if [ "$LEVEL" -le 2 ]; then
  exit 0
fi

[ ! -d "$CONTEXT_DIR" ] && exit 0

MARKER="${TMPDIR:-/tmp}/claude-ctx-injected-$SESSION_ID"
KEY="$LEVEL|$AREAS|$STAMP"
if [ -f "$MARKER" ] && [ "$(cat "$MARKER")" = "$KEY" ]; then
  exit 0
fi

NL=$'\n'
ADDITIONAL_CONTEXT=""

# Level 3 → inject ONLY declared areas
if [ "$LEVEL" = "3" ]; then
  for AREA in $AREAS; do
    AREA_FILE="$CONTEXT_DIR/$AREA.md"
    if [ -f "$AREA_FILE" ]; then
      ADDITIONAL_CONTEXT="$ADDITIONAL_CONTEXT${NL}### Context: $AREA${NL}$(cat "$AREA_FILE")${NL}"
    fi
  done
fi

# Level 4 → inject all contexts
if [ "$LEVEL" = "4" ]; then
  for CONTEXT_FILE in "$CONTEXT_DIR"/*.md; do
    [ -f "$CONTEXT_FILE" ] || continue
    AREA=$(basename "$CONTEXT_FILE" .md)
    ADDITIONAL_CONTEXT="$ADDITIONAL_CONTEXT${NL}### Context: $AREA${NL}$(cat "$CONTEXT_FILE")${NL}"
  done
fi

if [ -n "$ADDITIONAL_CONTEXT" ]; then
  echo "$KEY" > "$MARKER"
  python3 -c "
import json, sys
print(json.dumps({'hookSpecificOutput': {'hookEventName': 'UserPromptSubmit', 'additionalContext': sys.argv[1]}}))
" "$ADDITIONAL_CONTEXT"
fi

exit 0
