#!/bin/bash
# Hook: Stop v2.3
# Blocks at session end with CONCISE and CONSTRAINED message if 3+ files modified.

INPUT=$(cat)

# Avoid infinite loops
STOP_ACTIVE=$(echo "$INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('stop_hook_active', False))" 2>/dev/null)
if [ "$STOP_ACTIVE" = "True" ]; then
  exit 0
fi

CWD=$(echo "$INPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('cwd',''))" 2>/dev/null)
CLAUDE_DIR="$CWD/.claude"

if [ ! -d "$CLAUDE_DIR" ]; then
  exit 0
fi

# Count modified files
MODIFIED_LOG="$CLAUDE_DIR/.modified-files"
if [ ! -f "$MODIFIED_LOG" ]; then
  exit 0
fi

MODIFIED_COUNT=$(grep -c '[^[:space:]]' "$MODIFIED_LOG" 2>/dev/null)
MODIFIED_COUNT=${MODIFIED_COUNT:-0}

# Below 3 modified files: no block, too noisy
if [ "$MODIFIED_COUNT" -lt 3 ]; then
  exit 0
fi

MODIFIED_LIST=$(cat "$MODIFIED_LOG")

# Empty the log for next session
> "$MODIFIED_LOG"

python3 - "$MODIFIED_LIST" <<'PYEOF'
import json, sys

reason = """You modified 3+ files in this session. Update project memory following these STRICT CONSTRAINTS:

1. NO new exploration: NO Read/Glob/Grep on files not already touched in session.
2. NO subagents, NO Plan mode.
3. Use ONLY info already in current context + the modified files list below.
4. Don't switch model.
5. Output target: max 800 tokens total.

Procedure:
- For each touched area update .claude/context/[area].md (Decisions made and Investigations done sections).
- Update ERRORS.md ONLY if you found a serious anti-pattern.
- Update ARCHITECTURE.md ONLY if you changed project structure.
- At the end, 3-5 line summary and ask the user: 'Vuoi /clear ora o continuare in questa sessione?'.

Modified files:
""" + sys.argv[1]

print(json.dumps({"decision": "block", "reason": reason}))
PYEOF

exit 0
