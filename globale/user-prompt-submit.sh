#!/bin/bash
# Hook: UserPromptSubmit v2.1
# Reads .claude/.ctx-state to know which context level to load.
# If .ctx-state doesn't exist, FORCES Claude to show menu before proceeding.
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

CLAUDE_DIR="$CWD/.claude"
CTX_STATE="$CLAUDE_DIR/.ctx-state"
CONTEXT_DIR="$CLAUDE_DIR/context"

# Skip if no .claude/ in project (project without system)
[ ! -d "$CLAUDE_DIR" ] && exit 0

# If user is launching /ctx, let the slash command handle it
case "$PROMPT" in
  /ctx*) exit 0 ;;
esac

# If no state declared, FORCE Claude to show menu before proceeding
if [ ! -f "$CTX_STATE" ]; then
  python3 <<'PYEOF'
import json
menu = """⚠️ MANDATORY ACTION REQUIRED — DO NOT START THE USER'S TASK YET.

The user has not declared the context level for this session yet.
You MUST stop the current task and show this menu to the user as your VERY FIRST output. Then wait for the user to run `/ctx N`.

Show this menu verbatim to the user (in Italian intro, options as-is):

---
🎚️ Per questo task, scegli prima il livello di contesto:

  /ctx 0           → Vergine. Per: brainstorm, design generale, niente progetto.
  /ctx 1           → Scheletro locale (ARCHITECTURE + ERRORS). Per: fix mirati, task quick.
  /ctx 2           → Scheletro + parent. Per: feature cross-layer monorepo.
  /ctx 3 [area]    → Scheletro + context area specifica. Per: refactor profondo (es. /ctx 3 auth).
  /ctx 4           → Tutto. Per: decisioni architetturali grandi, refactor cross-area.

Lancia `/ctx [livello]` prima di procedere.
---

Do NOT execute the user's task yet. Just show the menu and wait."""
print(json.dumps({"additionalContext": menu}))
PYEOF
  exit 0
fi

# Read current state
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

# Levels 0, 1, 2 → nothing to inject here (handled by session-start.sh)
if [ "$LEVEL" -le 2 ]; then
  exit 0
fi

# Level 3 → inject ONLY declared areas
if [ "$LEVEL" = "3" ]; then
  [ ! -d "$CONTEXT_DIR" ] && exit 0
  [ -z "$AREAS" ] && exit 0

  ADDITIONAL_CONTEXT=""
  for AREA in $AREAS; do
    AREA_FILE="$CONTEXT_DIR/$AREA.md"
    if [ -f "$AREA_FILE" ]; then
      ADDITIONAL_CONTEXT="$ADDITIONAL_CONTEXT\n### Context: $AREA\n$(cat "$AREA_FILE")\n"
    fi
  done

  if [ -n "$ADDITIONAL_CONTEXT" ]; then
    python3 -c "
import json, sys
print(json.dumps({'additionalContext': sys.argv[1]}))
" "$ADDITIONAL_CONTEXT"
  fi
  exit 0
fi

# Level 4 → inject all contexts
if [ "$LEVEL" = "4" ]; then
  [ ! -d "$CONTEXT_DIR" ] && exit 0

  ADDITIONAL_CONTEXT=""
  for CONTEXT_FILE in "$CONTEXT_DIR"/*.md; do
    [ -f "$CONTEXT_FILE" ] || continue
    AREA=$(basename "$CONTEXT_FILE" .md)
    ADDITIONAL_CONTEXT="$ADDITIONAL_CONTEXT\n### Context: $AREA\n$(cat "$CONTEXT_FILE")\n"
  done

  if [ -n "$ADDITIONAL_CONTEXT" ]; then
    python3 -c "
import json, sys
print(json.dumps({'additionalContext': sys.argv[1]}))
" "$ADDITIONAL_CONTEXT"
  fi
  exit 0
fi

exit 0